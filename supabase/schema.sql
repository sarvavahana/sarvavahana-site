-- Sarvavahana Supabase setup
-- Before running: replace REPLACE_WITH_YOUR_ADMIN_EMAIL@example.com with your admin email.

create table if not exists public.admin_emails (
  email text primary key,
  created_at timestamptz not null default now()
);

insert into public.admin_emails (email)
values ('sarvavahana@gmail.com')
on conflict (email) do nothing;

create or replace function public.is_admin()
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.admin_emails
    where lower(email) = lower((auth.jwt() ->> 'email'))
  );
$$;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to authenticated;

create table if not exists public.bookings (
  id text primary key,
  data jsonb not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.app_state (
  key text primary key,
  value text not null,
  updated_at timestamptz not null default now()
);

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists bookings_touch_updated_at on public.bookings;
create trigger bookings_touch_updated_at
before update on public.bookings
for each row
execute function public.touch_updated_at();

drop trigger if exists app_state_touch_updated_at on public.app_state;
create trigger app_state_touch_updated_at
before update on public.app_state
for each row
execute function public.touch_updated_at();

alter table public.admin_emails enable row level security;
alter table public.bookings enable row level security;
alter table public.app_state enable row level security;

grant usage on schema public to anon, authenticated;
grant insert on public.bookings to anon;
grant select, insert, update, delete on public.bookings to authenticated;
grant select, insert, update on public.app_state to authenticated;

drop policy if exists "Public can submit bookings" on public.bookings;
create policy "Public can submit bookings"
on public.bookings
for insert
to anon
with check (
  id like 'bk_%'
  and jsonb_typeof(data) = 'object'
  and coalesce(data ->> 'type', '') in ('cars', 'buses', 'trucks', 'farmhouses')
  and length(coalesce(data ->> 'name', '')) between 1 and 120
  and length(coalesce(data ->> 'phone', '')) between 7 and 20
);

drop policy if exists "Admins can read bookings" on public.bookings;
create policy "Admins can read bookings"
on public.bookings
for select
to authenticated
using (public.is_admin());

drop policy if exists "Admins can update bookings" on public.bookings;
create policy "Admins can update bookings"
on public.bookings
for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "Admins can delete bookings" on public.bookings;
create policy "Admins can delete bookings"
on public.bookings
for delete
to authenticated
using (public.is_admin());

drop policy if exists "Admins can manage app state" on public.app_state;
create policy "Admins can manage app state"
on public.app_state
for all
to authenticated
using (public.is_admin())
with check (public.is_admin());
