import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const cors = {"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS"};
Deno.serve(async req=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return new Response("Method not allowed",{status:405,headers:cors});
 try{
  const body=await req.json(),media_id=String(body.media_id||""),reason=String(body.reason||"").trim();
  if(!/^[0-9a-f-]{36}$/i.test(media_id)||reason.length<5||reason.length>300)
   return new Response(JSON.stringify({error:"Choose a media item and enter a short reason."}),{status:400,headers:{...cors,"Content-Type":"application/json"}});
  const db=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const {error}=await db.from("wildlife_reports").insert({media_id,reason});
  if(error)throw error;
  return new Response(JSON.stringify({ok:true}),{headers:{...cors,"Content-Type":"application/json"}});
 }catch{return new Response(JSON.stringify({error:"Could not submit report."}),{status:500,headers:{...cors,"Content-Type":"application/json"}});}
});
