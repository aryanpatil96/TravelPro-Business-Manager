-- TravelPro database setup
-- Run this entire script in Supabase Dashboard > SQL Editor.
-- Each user's records are protected by Row Level Security (RLS).

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text,
  phone text,
  vehicle_type text not null default 'pickup' check (vehicle_type in ('travellers','pickup')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  client_name text not null,
  mobile text,
  service_start date not null,
  service_end date,
  rent numeric(12,2) not null check (rent > 0),
  location text,
  destination text,
  notes text,
  description text,
  created_at timestamptz not null default now(),
  constraint valid_service_dates check (service_end is null or service_end >= service_start)
);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  booking_id uuid not null references public.bookings(id) on delete cascade,
  amount numeric(12,2) not null check (amount > 0),
  paid_at date not null default current_date,
  method text,
  note text,
  created_at timestamptz not null default now()
);

create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  expense_type text not null check (expense_type in ('fuel','maintenance')),
  category text,
  amount numeric(12,2) not null check (amount > 0),
  expense_date date not null default current_date,
  expense_time time,
  provider text,
  description text,
  created_at timestamptz not null default now()
);

create index if not exists bookings_user_start_idx on public.bookings(user_id, service_start);
create index if not exists bookings_user_mobile_idx on public.bookings(user_id, mobile);
create index if not exists payments_user_booking_idx on public.payments(user_id, booking_id);
create index if not exists expenses_user_date_idx on public.expenses(user_id, expense_date);

alter table public.profiles enable row level security;
alter table public.bookings enable row level security;
alter table public.payments enable row level security;
alter table public.expenses enable row level security;

drop policy if exists "profile owner can read" on public.profiles;
create policy "profile owner can read" on public.profiles for select using (auth.uid() = id);
drop policy if exists "profile owner can insert" on public.profiles;
create policy "profile owner can insert" on public.profiles for insert with check (auth.uid() = id);
drop policy if exists "profile owner can update" on public.profiles;
create policy "profile owner can update" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "booking owner access" on public.bookings;
create policy "booking owner access" on public.bookings for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "payment owner access" on public.payments;
create policy "payment owner access" on public.payments for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "expense owner access" on public.expenses;
create policy "expense owner access" on public.expenses for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Create a profile automatically whenever an auth user signs up.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, email, phone, vehicle_type)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    new.email,
    new.raw_user_meta_data ->> 'phone',
    coalesce(new.raw_user_meta_data ->> 'vehicle_type', 'pickup')
  )
  on conflict (id) do update set
    full_name = excluded.full_name,
    email = excluded.email,
    phone = excluded.phone,
    vehicle_type = excluded.vehicle_type;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();
