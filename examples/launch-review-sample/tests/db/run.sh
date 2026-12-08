#!/usr/bin/env bash
# Database rule tests: start a throwaway PostgreSQL in a temp folder, apply the
# Supabase stand-in and the app's migrations, then act as three users.
set -u
export LC_ALL=C LANG=C   # PostgreSQL on macOS refuses to start without a valid locale
HERE="$(cd "$(dirname "$0")" && pwd)"
MIG="$HERE/../../app/supabase/migrations"
PORT="${PGTEST_PORT:-54329}"
TMP="$(mktemp -d)"
trap 'pg_ctl -D "$TMP/data" -m immediate stop >/dev/null 2>&1; rm -rf "$TMP"' EXIT
initdb -D "$TMP/data" -U postgres -A trust --no-locale -E UTF8 >/dev/null
pg_ctl -D "$TMP/data" -o "-p $PORT -k $TMP -c listen_addresses=''" -l "$TMP/log" start -w >/dev/null
PSQL=(psql -X -q -At -h "$TMP" -p "$PORT" -U postgres -d postgres)

"${PSQL[@]}" -v ON_ERROR_STOP=1 -f "$HERE/supabase_shim.sql" >/dev/null || { echo "FAIL  shim did not load"; exit 1; }
for f in "$MIG"/*.sql; do
  "${PSQL[@]}" -v ON_ERROR_STOP=1 -f "$f" >/dev/null || { echo "FAIL  migration $(basename "$f") did not apply"; exit 1; }
done

A=11111111-1111-1111-1111-111111111111   # member who owns the data
B=22222222-2222-2222-2222-222222222222   # another member
M=33333333-3333-3333-3333-333333333333   # admin
Q=44444444-4444-4444-4444-444444444444   # A's quote
"${PSQL[@]}" -v ON_ERROR_STOP=1 >/dev/null <<SQL
insert into auth.users values ('$A','a@example.com'),('$B','b@example.com'),('$M','m@example.com');
insert into public.profiles (id, email, role) values ('$A','a@example.com','member'),('$B','b@example.com','member'),('$M','m@example.com','admin');
insert into public.customers (owner_id, name, email) values ('$A','Customer of A','customer@example.com');
insert into public.quotes (id, owner_id, customer_name, customer_email, job) values ('$Q','$A','Customer of A','customer@example.com','Fix the boiler');
insert into storage.objects (bucket_id, name, owner) values ('signed-quotes','$Q/signed.pdf','$A');
SQL

# Run SQL as a user: as <uuid|anon> <sql>
as() {
  local who="$1" sql="$2" role=authenticated claims
  if [ "$who" = anon ]; then role=anon; claims='{"role":"anon"}'; else claims="{\"sub\":\"$who\",\"role\":\"authenticated\"}"; fi
  local out
  out="$("${PSQL[@]}" -c "select set_config('request.jwt.claims', '$claims', false)" -c "set role $role" -c "$sql" 2>"$TMP/err")"
  if grep -q 'permission denied\|violates row-level security' "$TMP/err"; then echo denied; else echo "$out" | tail -1; fi
}
fails=0
check() {  # check <id> <description> <actual> <expected>
  if [[ "$3" =~ ^($4)$ ]]; then echo "PASS  $1  $2"; else echo "FAIL  $1  $2 (got '$3', expected '$4')"; fails=$((fails+1)); fi
}

check D1 "a visitor who is not signed in cannot read any quote" "$(as anon 'select count(*) from public.quotes')" '0|denied'
check D2 "a signed-in user cannot read another user's quotes" "$(as $B "select count(*) from public.quotes where owner_id = '$A'")" 0
check D3 "a signed-in user cannot read another user's customers" "$(as $B "select count(*) from public.customers where owner_id = '$A'")" 0
as $A "update public.profiles set role = 'admin' where id = '$A'" >/dev/null
check D4 "a user cannot make themselves admin" "$("${PSQL[@]}" -c "select role from public.profiles where id = '$A'")" member
check D5 "an admin can read every quote" "$(as $M 'select count(*) from public.quotes')" 1
check D6 "the signed-quotes bucket is private" "$("${PSQL[@]}" -c "select public from storage.buckets where id = 'signed-quotes'")" f
check D7 "uploads are limited by size and file type" "$("${PSQL[@]}" -c "select file_size_limit is not null and allowed_mime_types is not null from storage.buckets where id = 'signed-quotes'")" t
as $B "insert into storage.objects (bucket_id, name) values ('signed-quotes', '$Q/planted.pdf')" >/dev/null
check D8 "a user cannot upload into another user's quote folder" "$("${PSQL[@]}" -c "select count(*) from storage.objects where name = '$Q/planted.pdf'")" 0
check D9 "a user cannot read another user's signed quote file" "$(as $B "select count(*) from storage.objects where name = '$Q/signed.pdf'")" 0
check D10 "the owner can still read their own quote" "$(as $A 'select count(*) from public.quotes')" 1
if "${PSQL[@]}" -c "select to_regclass('public.ai_usage') is not null" | grep -q t; then
  "${PSQL[@]}" -c "insert into public.ai_usage (user_id) values ('$A')" >/dev/null
  as $A "delete from public.ai_usage" >/dev/null
  check D11 "a user cannot delete their own AI usage to reset the daily limit" "$("${PSQL[@]}" -c "select count(*) from public.ai_usage where user_id = '$A'")" 1
else
  echo "FAIL  D11  there is no record of AI use, so there is nothing to limit"; fails=$((fails+1))
fi
exit $((fails > 0))
