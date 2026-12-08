-- Quotewell schema

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text,
  role text not null default 'member'
);

create table public.customers (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users (id),
  name text not null,
  email text,
  phone text
);

create table public.quotes (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references public.profiles (id),
  customer_name text not null,
  customer_email text,
  job text,
  body_html text,
  total numeric not null default 0,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
create policy "Profiles are viewable by signed-in users" on public.profiles for select to authenticated using (true);
create policy "Users can update their own profile" on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

alter table public.customers enable row level security;
create policy "Signed-in users can manage customers" on public.customers for all to authenticated using (true) with check (true);

-- quotes: row level security to be added later

insert into storage.buckets (id, name, public) values ('signed-quotes', 'signed-quotes', true);
create policy "Anyone can upload signed quotes" on storage.objects for insert to authenticated
  with check (bucket_id = 'signed-quotes');
