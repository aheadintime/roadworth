alter table public.maintenance_schedules
  add column schedule_type text not null default 'maintenance'
  check (schedule_type in ('maintenance', 'vehicle_tax', 'insurance', 'custom'));

alter table public.maintenance_schedules
  add column recurrence_months integer,
  add constraint maintenance_schedules_recurrence_months_check
    check (
      recurrence_months is null
      or (recurrence_months > 0 and due_date is not null)
    ),
  add constraint maintenance_schedules_single_date_recurrence_check
    check (recurrence_days is null or recurrence_months is null);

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

  if schedule_row.schedule_type = 'maintenance' then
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
  end if;

  if schedule_row.recurrence_days is null
    and schedule_row.recurrence_months is null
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
            when recurrence_months is not null
              then p_completed_at + make_interval(months => recurrence_months)
            when recurrence_days is not null
              then p_completed_at + make_interval(days => recurrence_days)
            else null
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
