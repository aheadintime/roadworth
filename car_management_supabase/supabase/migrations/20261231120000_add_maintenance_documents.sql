alter table public.maintenance_history
  add constraint maintenance_history_id_vehicle_owner_key
  unique (id, vehicle_id, owner_id);

create table public.maintenance_documents (
  id text primary key,
  owner_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  vehicle_id text not null,
  maintenance_history_id text not null,
  storage_path text not null unique,
  file_name text not null,
  content_type text not null
    check (content_type in (
      'application/pdf',
      'image/jpeg',
      'image/png',
      'image/webp'
    )),
  file_size bigint not null
    check (file_size > 0 and file_size <= 52428800),
  created_at timestamptz not null default now(),
  constraint maintenance_documents_storage_path_owner_check
    check (storage_path like owner_id::text || '/%'),
  constraint maintenance_documents_vehicle_owner_fkey
    foreign key (vehicle_id, owner_id)
    references public.vehicles (id, owner_id) on delete cascade,
  constraint maintenance_documents_history_vehicle_owner_fkey
    foreign key (maintenance_history_id, vehicle_id, owner_id)
    references public.maintenance_history (id, vehicle_id, owner_id)
    on delete cascade
);

create index maintenance_documents_history_idx
  on public.maintenance_documents (owner_id, maintenance_history_id);

alter table public.maintenance_documents enable row level security;

create policy maintenance_documents_owner_select
  on public.maintenance_documents
  for select to authenticated
  using ((select auth.uid()) = owner_id);

create policy maintenance_documents_owner_insert
  on public.maintenance_documents
  for insert to authenticated
  with check ((select auth.uid()) = owner_id);

create policy maintenance_documents_owner_delete
  on public.maintenance_documents
  for delete to authenticated
  using ((select auth.uid()) = owner_id);

revoke all on public.maintenance_documents from anon;
grant select, insert, delete on public.maintenance_documents to authenticated;

insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values (
  'maintenance-documents',
  'maintenance-documents',
  false,
  52428800,
  array['application/pdf', 'image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set public = false,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

create policy maintenance_documents_storage_owner_select
  on storage.objects
  for select to authenticated
  using (
    bucket_id = 'maintenance-documents'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and exists (
      select 1
      from public.maintenance_documents document
      where document.storage_path = name
        and document.owner_id = (select auth.uid())
    )
  );

create policy maintenance_documents_storage_owner_insert
  on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'maintenance-documents'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy maintenance_documents_storage_owner_delete
  on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'maintenance-documents'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
