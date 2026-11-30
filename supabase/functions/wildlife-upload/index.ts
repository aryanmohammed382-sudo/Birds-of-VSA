import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const allowed = new Map<string,string>([
  ["image/jpeg","image"],["image/png","image"],["image/webp","image"],
  ["image/gif","image"],["image/avif","image"],
  ["video/mp4","video"],["video/webm","video"],
  ["audio/mpeg","audio"],["audio/mp4","audio"],["audio/wav","audio"],["audio/ogg","audio"],
]);
const maxBytes = 25 * 1024 * 1024;

function reply(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status, headers: { ...cors, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return reply({ error: "Method not allowed" }, 405);

  try {
    const url = Deno.env.get("SUPABASE_URL")!;
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const turnstileSecret = Deno.env.get("TURNSTILE_SECRET_KEY")!;
    if (!url || !serviceKey || !turnstileSecret) return reply({ error: "Upload service is not configured yet." }, 503);

    const form = await req.formData();
    const file = form.get("file");
    const title = String(form.get("title") || "").trim();
    const species = String(form.get("species") || "").trim();
    const caption = String(form.get("caption") || "").trim();
    const contributor = String(form.get("contributor_name") || "").trim();
    const token = String(form.get("turnstile_token") || "");

    if (!(file instanceof File)) return reply({ error: "Choose a media file first." }, 400);
    if (!title || title.length > 100 || !species || species.length > 100 ||
        contributor.length < 2 || contributor.length > 60 || caption.length > 500) {
      return reply({ error: "Enter a title, species/subject and contributor name. Please check the field limits." }, 400);
    }
    const mime = (file.type || "").toLowerCase();
    const kind = allowed.get(mime);
    if (!kind) return reply({ error: "This file type is not supported. Use JPG, PNG, WebP, GIF, MP4, WebM, MP3, WAV or OGG." }, 415);
    if (file.size < 1 || file.size > maxBytes) return reply({ error: "Each file must be smaller than 25 MB." }, 413);

    const verify = await fetch("https://challenges.cloudflare.com/turnstile/v0/siteverify", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({ secret: turnstileSecret, response: token, remoteip: req.headers.get("x-forwarded-for")?.split(",")[0] || "" }),
    });
    const verdict = await verify.json();
    if (!verdict.success) return reply({ error: "Please complete the anti-spam check and try again." }, 403);

    const ip = req.headers.get("x-forwarded-for")?.split(",")[0] || "unknown";
    const supabase = createClient(url, serviceKey);
    const ipHashBytes = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(ip + (Deno.env.get("RATE_LIMIT_SALT") || "")));
    const ipHash = Array.from(new Uint8Array(ipHashBytes)).map(x=>x.toString(16).padStart(2,"0")).join("");

    // Atomic per-IP throttle: 5 successful uploads per 10-minute window.
    const { data: allowedRate, error: rateError } = await supabase.rpc("vsa_wildlife_allow_upload", { p_ip_hash: ipHash });
    if (rateError) return reply({ error: "Upload rate check is unavailable. Please try again later." }, 503);
    if (!allowedRate) return reply({ error: "Upload limit reached. Please wait ten minutes before uploading again." }, 429);

    const id = crypto.randomUUID();
    const ext = file.name.includes(".") ? file.name.split(".").pop()!.toLowerCase().replace(/[^a-z0-9]/g,"").slice(0,8) : "dat";
    const storagePath = id + "." + ext;
    const { error: storageError } = await supabase.storage.from("vsa-wildlife").upload(storagePath, file, {
      contentType: mime, upsert: false, cacheControl: "31536000",
    });
    if (storageError) return reply({ error: "Could not store this file: " + storageError.message }, 500);

    const { data: publicUrl } = supabase.storage.from("vsa-wildlife").getPublicUrl(storagePath);
    const { data, error } = await supabase.from("wildlife_media").insert({
      id, title, species, caption, contributor_name: contributor, media_kind: kind,
      file_name: file.name.slice(0,180), mime_type: mime, file_size: file.size,
      storage_path: storagePath,
    }).select("id,title,species,caption,contributor_name,media_kind,file_name,mime_type,file_size,created_at").single();

    if (error) {
      await supabase.storage.from("vsa-wildlife").remove([storagePath]);
      return reply({ error: "Could not publish this media item." }, 500);
    }
    return reply({ item: { ...data, public_url: publicUrl.publicUrl } }, 201);
  } catch (error) {
    return reply({ error: error instanceof Error ? error.message : "Unexpected upload error." }, 500);
  }
});
