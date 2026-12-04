-- Bely MVP schema. Run once in Supabase Dashboard > SQL Editor.
create extension if not exists pgcrypto;
create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null check (char_length(trim(full_name)) between 2 and 100),
  role text not null check (role in ('client', 'salon')),
  created_at timestamptz not null default now()
);

create table if not exists public.salons (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null unique references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 2 and 120),
  category text not null default 'Beleza',
  city text not null,
  address text not null default '',
  image_url text not null default '',
  whatsapp_phone text not null default '',
  latitude double precision,
  longitude double precision,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.services (
  id uuid primary key default gen_random_uuid(),
  salon_id uuid not null references public.salons(id) on delete cascade,
  name text not null,
  price numeric(10,2) not null check (price >= 0),
  duration_minutes integer not null check (duration_minutes between 5 and 600),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.available_slots (
  id uuid primary key default gen_random_uuid(),
  salon_id uuid not null references public.salons(id) on delete cascade,
  service_id uuid not null references public.services(id) on delete cascade,
  starts_at timestamptz not null,
  is_available boolean not null default true,
  created_at timestamptz not null default now(),
  unique (service_id, starts_at)
);

create or replace function public.validate_slot_service()
returns trigger language plpgsql set search_path = '' as $$
begin
  if not exists (select 1 from public.services sv where sv.id = new.service_id and sv.salon_id = new.salon_id) then
    raise exception 'The service must belong to this salon';
  end if;
  return new;
end;
$$;
drop trigger if exists slot_service_matches_salon on public.available_slots;
create trigger slot_service_matches_salon before insert or update on public.available_slots
  for each row execute function public.validate_slot_service();

create table if not exists public.appointments (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references auth.users(id) on delete cascade,
  salon_id uuid not null references public.salons(id) on delete cascade,
  service_id uuid not null references public.services(id) on delete restrict,
  slot_id uuid not null references public.available_slots(id) on delete restrict,
  starts_at timestamptz not null,
  price numeric(10,2) not null check (price >= 0),
  status text not null default 'requested' check (status in ('requested', 'confirmed', 'rejected', 'cancelled', 'completed')),
  created_at timestamptz not null default now()
);

create or replace function public.prevent_appointment_rewrite()
returns trigger language plpgsql set search_path = '' as $$
begin
  if new.id is distinct from old.id or new.client_id is distinct from old.client_id
     or new.salon_id is distinct from old.salon_id or new.service_id is distinct from old.service_id
     or new.slot_id is distinct from old.slot_id or new.starts_at is distinct from old.starts_at
     or new.price is distinct from old.price or new.created_at is distinct from old.created_at then
    raise exception 'Appointment details cannot be edited';
  end if;
  return new;
end;
$$;
drop trigger if exists appointment_fields_are_immutable on public.appointments;
create trigger appointment_fields_are_immutable before update on public.appointments
  for each row execute function public.prevent_appointment_rewrite();

-- Put a cancelled or rejected time back into the public availability list.
create or replace function private.release_cancelled_slot()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.status in ('cancelled', 'rejected') and old.status in ('requested', 'confirmed') then
    update public.available_slots set is_available = true where id = new.slot_id;
  end if;
  return new;
end;
$$;
revoke all on function private.release_cancelled_slot() from public, anon, authenticated;
drop trigger if exists release_slot_after_cancel on public.appointments;
create trigger release_slot_after_cancel after update of status on public.appointments
  for each row execute function private.release_cancelled_slot();

-- A time may be booked again after the client cancels or the salon rejects it.
create unique index if not exists one_active_booking_per_slot
  on public.appointments(slot_id)
  where status in ('requested', 'confirmed', 'completed');
create index if not exists appointments_client_date on public.appointments(client_id, starts_at);
create index if not exists appointments_salon_date on public.appointments(salon_id, starts_at);
create index if not exists services_salon_active on public.services(salon_id, is_active);

alter table public.profiles enable row level security;
alter table public.salons enable row level security;
alter table public.services enable row level security;
alter table public.available_slots enable row level security;
alter table public.appointments enable row level security;

grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on public.salons to authenticated;
grant select, insert, update, delete on public.services to authenticated;
grant select, insert, update, delete on public.available_slots to authenticated;
grant select, update on public.appointments to authenticated;
grant select on public.salons, public.services, public.available_slots to anon;

create policy "profile owner can read" on public.profiles for select to authenticated
  using (id = (select auth.uid()));
create policy "profile owner can create" on public.profiles for insert to authenticated
  with check (id = (select auth.uid()));
create policy "profile owner can update" on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));
-- A salon owner can see the name of a client who booked that owner's salon.
create policy "appointment participants can see client names" on public.profiles for select to authenticated
  using (exists (
    select 1 from public.appointments a join public.salons s on s.id = a.salon_id
    where a.client_id = profiles.id and s.owner_id = (select auth.uid())
  ));

create policy "active salons are public" on public.salons for select to anon, authenticated
  using (is_active or owner_id = (select auth.uid()));
create policy "owner manages own salon" on public.salons for all to authenticated
  using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));

create policy "active services are public" on public.services for select to anon, authenticated
  using (is_active or exists (select 1 from public.salons s where s.id = salon_id and s.owner_id = (select auth.uid())));
create policy "salon owner manages services" on public.services for all to authenticated
  using (exists (select 1 from public.salons s where s.id = salon_id and s.owner_id = (select auth.uid())))
  with check (exists (select 1 from public.salons s where s.id = salon_id and s.owner_id = (select auth.uid())));

create policy "slots are public to read" on public.available_slots for select to anon, authenticated using (true);
create policy "salon owner manages slots" on public.available_slots for all to authenticated
  using (exists (select 1 from public.salons s where s.id = salon_id and s.owner_id = (select auth.uid())))
  with check (exists (select 1 from public.salons s where s.id = salon_id and s.owner_id = (select auth.uid())));

create policy "appointment participants can read" on public.appointments for select to authenticated
  using (client_id = (select auth.uid()) or exists (select 1 from public.salons s where s.id = salon_id and s.owner_id = (select auth.uid())));
create policy "client can cancel own appointment" on public.appointments for update to authenticated
  using (client_id = (select auth.uid())) with check (client_id = (select auth.uid()) and status = 'cancelled');
create policy "salon owner can update appointment status" on public.appointments for update to authenticated
  using (exists (select 1 from public.salons s where s.id = salon_id and s.owner_id = (select auth.uid())))
  with check (exists (select 1 from public.salons s where s.id = salon_id and s.owner_id = (select auth.uid())) and status in ('confirmed', 'rejected', 'completed'));

-- Private helper performs the atomic write after checking the authenticated caller.
create or replace function private.create_booking(p_salon_id uuid, p_service_id uuid, p_slot_id uuid)
returns uuid
language plpgsql security definer set search_path = ''
as $$
declare
  v_client_id uuid := auth.uid();
  v_starts_at timestamptz;
  v_price numeric(10,2);
  v_appointment_id uuid;
begin
  if v_client_id is null then raise exception 'Authentication required'; end if;
  select sl.starts_at, sv.price into v_starts_at, v_price
    from public.available_slots sl
    join public.services sv on sv.id = sl.service_id and sv.is_active
    join public.salons sa on sa.id = sl.salon_id and sa.is_active
    where sl.id = p_slot_id and sl.salon_id = p_salon_id and sl.service_id = p_service_id
      and sl.is_available and sl.starts_at > now()
    for update of sl;
  if v_starts_at is null then raise exception 'This time is no longer available'; end if;
  insert into public.appointments(client_id, salon_id, service_id, slot_id, starts_at, price, status)
    values (v_client_id, p_salon_id, p_service_id, p_slot_id, v_starts_at, v_price, 'requested')
    returning id into v_appointment_id;
  update public.available_slots set is_available = false where id = p_slot_id;
  return v_appointment_id;
end;
$$;
revoke all on function private.create_booking(uuid, uuid, uuid) from public, anon;
grant execute on function private.create_booking(uuid, uuid, uuid) to authenticated;

-- PostgREST can call this invoker wrapper; the privileged implementation stays outside exposed schemas.
create or replace function public.create_booking(p_salon_id uuid, p_service_id uuid, p_slot_id uuid)
returns uuid language sql security invoker set search_path = ''
as $$ select private.create_booking(p_salon_id, p_service_id, p_slot_id); $$;
revoke all on function public.create_booking(uuid, uuid, uuid) from public, anon;
grant execute on function public.create_booking(uuid, uuid, uuid) to authenticated;

-- This view uses the caller's table policies (Postgres 15+ on Supabase).
create or replace view public.appointments_view with (security_invoker = true) as
select a.id, a.client_id, s.owner_id, a.status, a.starts_at, a.price,
       sv.name as service_name, sv.duration_minutes, s.name as salon_name, p.full_name as client_name
from public.appointments a
join public.salons s on s.id = a.salon_id
join public.services sv on sv.id = a.service_id
left join public.profiles p on p.id = a.client_id;
grant select on public.appointments_view to authenticated;
