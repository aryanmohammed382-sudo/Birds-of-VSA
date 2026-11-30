# Shared VSA Wildlife backend

This repository's GitHub Pages frontend needs a separately provisioned Supabase project. Do not put the service-role key or Turnstile secret in this repository or browser code.

## Provisioning

1. Create a Supabase project.
2. In SQL Editor, run `schema.sql`.
3. Add the atomic rate-limit function below in SQL Editor.
4. Create a Cloudflare Turnstile widget for the published GitHub Pages domain and note its **site key**. Keep its **secret key** private.
5. Deploy the Edge Functions in `functions/wildlife-upload` and `functions/wildlife-report` with Supabase CLI.
6. Set function secrets: `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, `TURNSTILE_SECRET_KEY`, and a long random `RATE_LIMIT_SALT`. Supabase normally supplies the first two automatically to deployed functions; set the latter two as secrets.
7. Give the frontend only the project URL, anon/publishable key, and Turnstile site key. Never expose the service-role key.

### Atomic rate-limit function

```sql
create table if not exists public.wildlife_upload_limits (
  ip_hash text primary key,
  window_started_at timestamptz not null,
  upload_count integer not null default 0
);
alter table public.wildlife_upload_limits enable row level security;
revoke all on public.wildlife_upload_limits from anon, authenticated;

create or replace function public.vsa_wildlife_allow_upload(p_ip_hash text)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare current_row public.wildlife_upload_limits%rowtype;
begin
  insert into public.wildlife_upload_limits(ip_hash,window_started_at,upload_count)
  values(p_ip_hash,now(),1)
  on conflict(ip_hash) do nothing;

  select * into current_row from public.wildlife_upload_limits
  where ip_hash=p_ip_hash for update;

  if current_row.window_started_at < now() - interval '10 minutes' then
    update public.wildlife_upload_limits
      set window_started_at=now(),upload_count=1 where ip_hash=p_ip_hash;
    return true;
  elsif current_row.upload_count < 5 then
    update public.wildlife_upload_limits
      set upload_count=upload_count+1 where ip_hash=p_ip_hash;
    return true;
  end if;
  return false;
end;
$$;
revoke all on function public.vsa_wildlife_allow_upload(text) from public, anon, authenticated;
grant execute on function public.vsa_wildlife_allow_upload(text) to service_role;
```

## Behaviour and safeguards

- New uploads publish immediately after server-side validation.
- Contributor name, title and species/subject are required.
- Accepted files are images, MP4/WebM video and MP3/M4A/WAV/OGG audio, maximum 25 MB each.
- Cloudflare Turnstile and a five-upload-per-IP-hash/10-minute throttle reduce spam.
- Public visitors can read the approved/published catalogue and submit reports. They cannot write directly to Storage or delete/edit catalogue rows.
- Reports are private and require an administrator to review in Supabase. This is automated abuse prevention plus community reporting, not human pre-moderation.
- Public URLs are accessible to anyone. Do not upload private or sensitive material.

## Frontend configuration

The frontend will be switched to shared mode after the Supabase project URL, anon/publishable key and Turnstile site key are supplied. These public values may be embedded in the GitHub Pages site; the service-role key and Turnstile secret must never be.
