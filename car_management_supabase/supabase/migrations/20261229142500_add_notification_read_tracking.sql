alter table public.notification_deliveries
  add column read_at timestamptz;

create index notification_deliveries_unread_owner_idx
  on public.notification_deliveries (owner_id, sent_at desc)
  where status = 'sent' and read_at is null;

create policy notification_deliveries_owner_select
  on public.notification_deliveries
  for select to authenticated
  using ((select auth.uid()) = owner_id);

create policy notification_deliveries_owner_mark_read
  on public.notification_deliveries
  for update to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

grant select on public.notification_deliveries to authenticated;
grant update (read_at) on public.notification_deliveries to authenticated;
