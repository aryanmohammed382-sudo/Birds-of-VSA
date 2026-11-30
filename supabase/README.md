# Shared VSA Wildlife gallery

The GitHub Pages frontend connects directly to the Supabase project configured in `index.html`.

## Live project

- Supabase project: `VSA Wildlife`
- Region: `ap-south-1` (Mumbai)
- Storage bucket: `vsa-wildlife` (public)
- Database table: `public.wildlife_media`
- Upload approval: none; successful uploads are published immediately.

## Access model

- Anyone can view the public gallery and open its media URLs.
- Visitors receive a private anonymous Supabase identity automatically; no account form is shown.
- A contributor can delete only media uploaded under that anonymous identity.
- Other visitors cannot delete or edit someone else's media.
- Anonymous sign-in must be enabled once in Supabase: **Authentication → Providers → Anonymous Sign-Ins → Enable**, then save.
- The frontend contains only the Supabase publishable key. Never place a service-role or secret key in GitHub Pages.
- Images, videos and audio are public. Do not upload private, sensitive or copyrighted material without permission.

## Upload restrictions

- Maximum 25 MB per file.
- Allowed images: JPEG, PNG, WebP, GIF, AVIF.
- Allowed video: MP4, WebM, MOV.
- Allowed audio: MP3, M4A, WAV, OGG, AAC.
- Contributor name, title, species, location and caption are optional; sensible defaults are applied.

## How the gallery works

- Choose or drag files directly into the gallery; upload begins automatically.
- Files are stored in the shared Supabase bucket and appear in the public gallery for everyone.
- There is no local-media library or manual transfer step.
- A **Delete my media** control appears only on media owned by the current browser's anonymous identity. Clearing browser site data or switching browsers/devices may lose that identity, so do not clear site data if you need to retain deletion access to previous uploads.

## Database setup

The live project has already been provisioned. To recreate the schema in another project, run `schema.sql` in its Supabase SQL Editor. The live ownership migration has also been applied to the existing project.

## Important operational note

Uploads are intentionally open and immediate. Public upload endpoints can be abused or incur storage/bandwidth costs. Current protections include allowed MIME types, a 25 MB limit, database constraints and owner-scoped deletion; there is no CAPTCHA, per-user quota or human moderation.
