-- Fix 2 (checks 4 and 5): every table denies by default; each user sees their own rows;
-- admins are recognised by the database, not by the React app.

-- Who is an admin, decided on the server. security definer so the check can read profiles
-- without being blocked by the policies below; search_path pinned so it cannot be hijacked.
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
$$;
revoke execute on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

-- Visitors who are not signed in get nothing at all.
revoke all on public.profiles, public.customers, public.quotes from anon;

-- profiles: read your own (admins read all); you may change your email, never your role.
drop policy "Profiles are viewable by signed-in users" on public.profiles;
drop policy "Users can update their own profile" on public.profiles;
create policy "Read own profile, admins read all" on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_admin());
create policy "Update own profile" on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());
revoke update on public.profiles from authenticated;
grant update (email) on public.profiles to authenticated;

-- customers: each user manages their own.
drop policy "Signed-in users can manage customers" on public.customers;
create policy "Manage own customers" on public.customers for all to authenticated
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "Admins read all customers" on public.customers for select to authenticated
  using (public.is_admin());

-- quotes: row level security was never switched on, so anyone with the public key could read every quote.
alter table public.quotes enable row level security;
create policy "Manage own quotes" on public.quotes for all to authenticated
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "Admins read all quotes" on public.quotes for select to authenticated
  using (public.is_admin());
