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
- Anyone can upload supported media without signing in.
- Public visitors cannot update or delete gallery records.
- The frontend contains only the Supabase publishable key. Never place a service-role or secret key in GitHub Pages.
- Images, videos and audio are public. Do not upload private, sensitive or copyrighted material without permission.

## Upload restrictions

- Maximum 25 MB per file.
- Allowed images: JPEG, PNG, WebP, GIF, AVIF.
- Allowed video: MP4, WebM, MOV.
- Allowed audio: MP3, M4A, WAV, OGG, AAC.
- Contributor name and title are required; species, location and notes are optional.

## Database setup

The live project has already been provisioned. To recreate the schema in another project, run `schema.sql` in its Supabase SQL Editor.

## Important operational note

Because uploads are intentionally open and immediate, the public upload endpoint can be abused or incur storage/bandwidth costs. Current protections are file-type and file-size restrictions plus database constraints; there is no login, CAPTCHA, per-user quota or human moderation. If abuse occurs, restrict the upload policy or add an authenticated upload flow.