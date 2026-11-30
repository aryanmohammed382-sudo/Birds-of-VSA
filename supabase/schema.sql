-- Shared VSA Wildlife gallery schema.
-- Public visitors can view and immediately publish media.
-- Public bucket files are world-readable; public uploads are intentionally enabled.

create extension if not exists pgcrypto;

create table if not exists public.wildlife_media (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 100),
  species text not null default '' check (char_length(species) <= 100),
  caption text not null default '' check (char_length(caption) <= 500),
  contributor_name text not null check (char_length(contributor_name) between 2 and 60),
  location text not null default '' check (char_length(location) <= 160),
  media_kind text not null check (media_kind in ('image','video','audio')),
  file_name text not null check (char_length(file_name) between 1 and 180),
  mime_type text not null,
  file_size bigint not null check (file_size > 0 and file_size <= 26214400),
  storage_path text not null unique,
  owner_id uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

alter table public.wildlife_media enable row level security;
revoke all on table public.wildlife_media from anon, authenticated;
grant select, insert on table public.wildlife_media to anon, authenticated;
grant delete on table public.wildlife_media to authenticated;

drop policy if exists "Public can view VSA wildlife media" on public.wildlife_media;
create policy "Public can view VSA wildlife media"
on public.wildlife_media for select to anon, authenticated using (true);

drop policy if exists "Visitors can publish VSA wildlife media" on public.wildlife_media;
create policy "Anonymous visitors can publish VSA wildlife media"
on public.wildlife_media for insert to anon
with check (
  owner_id is null
  and char_length(title) between 1 and 100
  and char_length(contributor_name) between 2 and 60
  and file_size > 0 and file_size <= 26214400
  and media_kind in ('image','video','audio')
);
create policy "Signed-in contributors can publish their own VSA wildlife media"
on public.wildlife_media for insert to authenticated
with check (
  owner_id = auth.uid()
  and char_length(title) between 1 and 100
  and char_length(contributor_name) between 2 and 60
  and file_size > 0 and file_size <= 26214400
  and media_kind in ('image','video','audio')
);

revoke update, delete on public.wildlife_media from anon, authenticated;
grant delete on public.wildlife_media to authenticated;

drop policy if exists "Contributors can delete their own VSA wildlife media" on public.wildlife_media;
create policy "Contributors can delete their own VSA wildlife media"
on public.wildlife_media for delete to authenticated
using (owner_id = auth.uid());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'vsa-wildlife', 'vsa-wildlife', true, 26214400,
  array['image/jpeg','image/png','image/webp','image/gif','image/avif',
        'video/mp4','video/webm','video/quicktime',
        'audio/mpeg','audio/mp4','audio/wav','audio/ogg','audio/aac']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Anyone can upload VSA wildlife media" on storage.objects;
create policy "Anonymous visitors can upload VSA wildlife media"
on storage.objects for insert to anon
with check (bucket_id = 'vsa-wildlife');
create policy "Contributors can upload into their own VSA Wildlife folder"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'vsa-wildlife'
  and (storage.foldername(name))[1] = auth.uid()::text
);

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'wildlife_media'
  ) then
    alter publication supabase_realtime add table public.wildlife_media;
  end if;
end $$;


drop policy if exists "Owners can delete their own VSA wildlife files" on storage.objects;
create policy "Owners can delete their own VSA wildlife files"
on storage.objects for delete to authenticated
using (
  bucket_id = 'vsa-wildlife'
  and (storage.foldername(name))[1] = auth.uid()::text
);
