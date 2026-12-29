alter table public.vehicles
  add column if not exists created_at timestamptz not null default now();

alter table public.odometer_logs
  add column if not exists created_at timestamptz;
update public.odometer_logs
  set created_at = date
  where created_at is null;
alter table public.odometer_logs
  alter column created_at set default now(),
  alter column created_at set not null;

alter table public.fuel_logs
  add column if not exists created_at timestamptz;
update public.fuel_logs
  set created_at = date
  where created_at is null;
alter table public.fuel_logs
  alter column created_at set default now(),
  alter column created_at set not null;

create table public.maintenance_schedules (
  id text primary key,
  owner_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  vehicle_id text not null,
  category text not null,
  note text not null default '',
  due_date timestamptz,
  due_odometer integer,
  recurrence_days integer,
  recurrence_odometer integer,
  is_active boolean not null default true,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint maintenance_schedules_due_check
    check (due_date is not null or due_odometer is not null),
  constraint maintenance_schedules_recurrence_check
    check (
      recurrence_days is null
      or (recurrence_days > 0 and due_date is not null)
    ),
  constraint maintenance_schedules_odometer_check
    check (
      (due_odometer is null or due_odometer >= 0)
      and (
        recurrence_odometer is null
        or (recurrence_odometer > 0 and due_odometer is not null)
      )
    ),
  constraint maintenance_schedules_vehicle_owner_fkey
    foreign key (vehicle_id, owner_id)
    references public.vehicles (id, owner_id) on delete cascade
);

create index maintenance_schedules_owner_vehicle_idx
  on public.maintenance_schedules (owner_id, vehicle_id);
create index maintenance_schedules_due_date_idx
  on public.maintenance_schedules (due_date)
  where is_active;

create table public.web_push_subscriptions (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  endpoint text not null unique,
  p256dh text not null,
  auth text not null,
  language_code text not null default 'en'
    check (language_code in ('en', 'it')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index web_push_subscriptions_owner_idx
  on public.web_push_subscriptions (owner_id);

create table public.notification_deliveries (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null
    references auth.users (id) on delete cascade,
  vehicle_id text not null,
  schedule_id text
    references public.maintenance_schedules (id) on delete cascade,
  notification_type text not null
    check (notification_type in ('maintenance_due', 'odometer_inactive')),
  dedupe_key text not null,
  status text not null default 'pending'
    check (status in ('pending', 'sent', 'failed')),
  attempt_count integer not null default 1,
  last_attempt_at timestamptz not null default now(),
  sent_at timestamptz,
  created_at timestamptz not null default now(),
  constraint notification_deliveries_owner_key_unique
    unique (owner_id, dedupe_key),
  constraint notification_deliveries_vehicle_owner_fkey
    foreign key (vehicle_id, owner_id)
    references public.vehicles (id, owner_id) on delete cascade
);

create index notification_deliveries_schedule_idx
  on public.notification_deliveries (schedule_id)
  where schedule_id is not null;

alter table public.maintenance_schedules enable row level security;
alter table public.web_push_subscriptions enable row level security;
alter table public.notification_deliveries enable row level security;

create policy owner_access
  on public.maintenance_schedules
  for all to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

create policy owner_access
  on public.web_push_subscriptions
  for all to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

revoke all on public.maintenance_schedules from anon;
revoke all on public.web_push_subscriptions from anon;
revoke all on public.notification_deliveries from anon, authenticated;

grant select, insert, update, delete
  on public.maintenance_schedules, public.web_push_subscriptions
  to authenticated;
grant select
  on public.vehicles, public.fuel_logs, public.odometer_logs,
     public.maintenance_schedules, public.web_push_subscriptions
  to service_role;
grant delete on public.web_push_subscriptions to service_role;
grant select, insert, update, delete
  on public.notification_deliveries
  to service_role;

create or replace function public.complete_maintenance_schedule(
  p_schedule_id text,
  p_completed_at timestamptz,
  p_odometer_value integer,
  p_cost numeric,
  p_currency text,
  p_note text
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  schedule_row public.maintenance_schedules%rowtype;
begin
  select *
    into schedule_row
    from public.maintenance_schedules
    where id = p_schedule_id
      and owner_id = auth.uid()
    for update;

  if not found then
    raise exception 'Maintenance schedule not found.';
  end if;

  if not schedule_row.is_active then
    raise exception 'Maintenance schedule is already completed.';
  end if;

  if p_cost < 0 or p_odometer_value < 0 then
    raise exception 'Cost and odometer values must be non-negative.';
  end if;

  insert into public.maintenance_history (
    id,
    owner_id,
    vehicle_id,
    date,
    note,
    category,
    cost,
    currency
  )
  values (
    pg_catalog.gen_random_uuid()::text,
    auth.uid(),
    schedule_row.vehicle_id,
    p_completed_at,
    p_note,
    schedule_row.category,
    p_cost,
    p_currency
  );

  if schedule_row.recurrence_days is null
    and schedule_row.recurrence_odometer is null then
    update public.maintenance_schedules
      set is_active = false,
          completed_at = p_completed_at,
          updated_at = now()
      where id = p_schedule_id
        and owner_id = auth.uid();
  else
    update public.maintenance_schedules
      set due_date = case
            when recurrence_days is null then null
            else p_completed_at + make_interval(days => recurrence_days)
          end,
          due_odometer = case
            when recurrence_odometer is null then null
            else p_odometer_value + recurrence_odometer
          end,
          completed_at = p_completed_at,
          updated_at = now()
      where id = p_schedule_id
        and owner_id = auth.uid();
  end if;
end;
$$;

create or replace function public.claim_notification_delivery(
  p_owner_id uuid,
  p_vehicle_id text,
  p_schedule_id text,
  p_notification_type text,
  p_dedupe_key text
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  claimed_id uuid;
begin
  insert into public.notification_deliveries (
    owner_id,
    vehicle_id,
    schedule_id,
    notification_type,
    dedupe_key,
    status
  )
  values (
    p_owner_id,
    p_vehicle_id,
    p_schedule_id,
    p_notification_type,
    p_dedupe_key,
    'pending'
  )
  on conflict (owner_id, dedupe_key) do update
    set status = 'pending',
        attempt_count = public.notification_deliveries.attempt_count + 1,
        last_attempt_at = now()
    where (
      public.notification_deliveries.status in ('failed', 'pending')
      and public.notification_deliveries.last_attempt_at
        < now() - interval '15 minutes'
    )
  returning id into claimed_id;

  return claimed_id is not null;
end;
$$;

revoke all on function public.complete_maintenance_schedule(
  text, timestamptz, integer, numeric, text, text
) from public, anon;
grant execute on function public.complete_maintenance_schedule(
  text, timestamptz, integer, numeric, text, text
) to authenticated;

revoke all on function public.claim_notification_delivery(
  uuid, text, text, text, text
) from public, anon, authenticated;
grant execute on function public.claim_notification_delivery(
  uuid, text, text, text, text
) to service_role;
