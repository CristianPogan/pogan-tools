-- Fix 4 (checks 7 and 8): quotes store the AI draft as data, not HTML; AI use is counted per user.

alter table public.quotes add column greeting text, add column lines jsonb;

create table public.ai_usage (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id),
  tokens integer,
  created_at timestamptz not null default now()
);
alter table public.ai_usage enable row level security;
revoke all on public.ai_usage from anon;
-- Users may add and read their own usage, never change or delete it, so the daily limit cannot be reset.
revoke update, delete on public.ai_usage from authenticated;
create policy "Record own AI use" on public.ai_usage for insert to authenticated with check (user_id = auth.uid());
create policy "Read own AI use" on public.ai_usage for select to authenticated using (user_id = auth.uid());
