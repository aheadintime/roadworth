create table public.vehicles (
  id text primary key,
  owner_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  make text not null,
  model text not null,
  year integer not null,
  plate text not null,
  vin text not null,
  starting_odometer integer not null,
  nickname text not null,
  constraint vehicles_id_owner_id_key unique (id, owner_id)
);

create table public.fuel_logs (
  id text primary key,
  owner_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  vehicle_id text not null,
  date timestamptz not null,
  current_odometer_value integer not null,
  amount_of_litres numeric not null,
  total_cost numeric not null,
  currency text not null,
  constraint fuel_logs_vehicle_owner_fkey
    foreign key (vehicle_id, owner_id)
    references public.vehicles (id, owner_id) on delete cascade
);

create table public.odometer_logs (
  id text primary key,
  owner_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  vehicle_id text not null,
  date timestamptz not null,
  odometer_value integer not null,
  constraint odometer_logs_vehicle_owner_fkey
    foreign key (vehicle_id, owner_id)
    references public.vehicles (id, owner_id) on delete cascade
);

create table public.maintenance_history (
  id text primary key,
  owner_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  vehicle_id text not null,
  date timestamptz not null,
  note text not null,
  category text not null,
  cost numeric not null,
  currency text not null,
  attachment_references text[] not null default '{}',
  constraint maintenance_history_vehicle_owner_fkey
    foreign key (vehicle_id, owner_id)
    references public.vehicles (id, owner_id) on delete cascade
);

create index vehicles_owner_id_idx
  on public.vehicles (owner_id);
create index fuel_logs_owner_vehicle_idx
  on public.fuel_logs (owner_id, vehicle_id);
create index odometer_logs_owner_vehicle_idx
  on public.odometer_logs (owner_id, vehicle_id);
create index maintenance_history_owner_vehicle_idx
  on public.maintenance_history (owner_id, vehicle_id);

alter table public.vehicles enable row level security;
alter table public.fuel_logs enable row level security;
alter table public.odometer_logs enable row level security;
alter table public.maintenance_history enable row level security;

create policy owner_access
  on public.vehicles
  for all to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

create policy owner_access
  on public.fuel_logs
  for all to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

create policy owner_access
  on public.odometer_logs
  for all to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

create policy owner_access
  on public.maintenance_history
  for all to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

revoke all on public.vehicles from anon;
revoke all on public.fuel_logs from anon;
revoke all on public.odometer_logs from anon;
revoke all on public.maintenance_history from anon;

grant select, insert, update, delete
  on public.vehicles, public.fuel_logs, public.odometer_logs,
    public.maintenance_history
  to authenticated;
