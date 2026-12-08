#!/usr/bin/env bash
# Runs every check for the launch-review sample. Needs PostgreSQL 15+ (initdb, pg_ctl, psql) and Node 22.6+.
# For the bundle scan (S9), run `npm install` in app/ first.
cd "$(dirname "$0")"
echo "== Code and bundle (tests/static.sh)"; bash tests/static.sh; s=$?
echo; echo "== Database rules (tests/db/run.sh)"; bash tests/db/run.sh; d=$?
echo; echo "== AI edge function (tests/edge/draft-quote.test.ts)"
if [ -f app/supabase/functions/draft-quote/handler.ts ]; then
  node --experimental-strip-types --no-warnings --test --test-reporter=spec tests/edge/draft-quote.test.ts 2>&1 | grep -E '^\s*(✔|✖)' | sed -E 's/ \([0-9.]+ms\)//'; e=${PIPESTATUS[0]}
else
  echo "FAIL  E1-E8  there is no server-side function: the AI is called from the browser"; e=1
fi
echo; if [ $((s+d+e)) -eq 0 ]; then echo "ALL CHECKS PASS"; else echo "SOME CHECKS FAIL"; fi
exit $((s+d+e > 0))
