-- VSA Wildlife shared media catalogue.
-- Run in the Supabase SQL Editor. Storage uploads are performed only by the
-- wildlife-upload Edge Function (service role); visitors cannot write storage directly.

create extension if not exists pgcrypto;

create table if not exists public.wildlife_media (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 100),
  species text not null check (char_length(species) between 1 and 100),
  caption text not null default '' check (char_length(caption) <= 500),
  contributor_name text not null check (char_length(contributor_name) between 2 and 60),
  media_kind text not null check (media_kind in ('image','video','audio')),
  file_name text not null check (char_length(file_name) between 1 and 180),
  mime_type text not null,
  file_size bigint not null check (file_size > 0 and file_size <= 26214400),
  storage_path text not null unique,
  created_at timestamptz not null default now()
);

alter table public.wildlife_media enable row level security;

drop policy if exists "Public can view VSA wildlife media" on public.wildlife_media;
create policy "Public can view VSA wildlife media"
on public.wildlife_media for select to anon, authenticated using (true);

-- No public INSERT/UPDATE/DELETE policy. Writes go through the Edge Function,
-- which validates the CAPTCHA, content type, file size and upload rate.

create table if not exists public.wildlife_reports (
  id uuid primary key default gen_random_uuid(),
  media_id uuid not null references public.wildlife_media(id) on delete cascade,
  reason text not null check (char_length(reason) between 5 and 300),
  created_at timestamptz not null default now()
);
alter table public.wildlife_reports enable row level security;

drop policy if exists "Visitors can report wildlife media" on public.wildlife_reports;
create policy "Visitors can report wildlife media"
on public.wildlife_reports for insert to anon, authenticated
with check (char_length(reason) between 5 and 300);

-- Reports are private; only service-role functions/admins can read them.
revoke all on public.wildlife_reports from anon, authenticated;
grant insert on public.wildlife_reports to anon, authenticated;

-- Public read-only catalogue.
grant select on public.wildlife_media to anon, authenticated;
revoke insert, update, delete on public.wildlife_media from anon, authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'vsa-wildlife',
  'vsa-wildlife',
  true,
  26214400,
  array['image/jpeg','image/png','image/webp','image/gif','image/avif',
        'video/mp4','video/webm','audio/mpeg','audio/mp4','audio/wav','audio/ogg']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Deliberately no anon/authenticated storage write policy.
