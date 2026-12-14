import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function respond(body: Record<string, unknown>, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return respond({ error: "Method not allowed." }, 405);
  }

  const authorization = request.headers.get("Authorization");
  const accessToken = authorization?.match(/^Bearer\s+(.+)$/i)?.[1];
  if (!accessToken) return respond({ error: "Sign-in is required." }, 401);

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !serviceRoleKey) {
    return respond({ error: "The server-side Supabase admin credentials are not configured." }, 500);
  }

  const adminClient = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const { data: { user }, error: authError } = await adminClient.auth.getUser(accessToken);
  if (authError || !user || user.app_metadata?.role !== "admin") {
    return respond({ error: "Admin access is required." }, 403);
  }

  let payload: { action?: string; email?: string; userId?: string };
  try {
    payload = await request.json();
  } catch {
    return respond({ error: "Request body must be valid JSON." }, 400);
  }

  if (payload.action === "invite") {
    const email = payload.email?.trim().toLowerCase();
    if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      return respond({ error: "A valid email address is required." }, 400);
    }

    const { data, error } = await adminClient.auth.admin.inviteUserByEmail(email);
    if (error) return respond({ error: error.message }, 400);
    return respond({ userId: data.user.id });
  }

  if (payload.action === "delete") {
    const userId = payload.userId;
    if (!userId || !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(userId)) {
      return respond({ error: "A valid user ID is required." }, 400);
    }
    if (userId === user.id) return respond({ error: "You cannot delete your own admin account." }, 400);

    const { data: target, error: targetError } = await adminClient.auth.admin.getUserById(userId);
    if (targetError) return respond({ error: targetError.message }, 400);
    if (target.user.app_metadata?.role === "admin") {
      return respond({ error: "Admin accounts cannot be deleted here." }, 400);
    }

    const { error } = await adminClient.auth.admin.deleteUser(userId);
    if (error) return respond({ error: error.message }, 400);
    return respond({ success: true });
  }

  return respond({ error: "Unsupported admin action." }, 400);
});
