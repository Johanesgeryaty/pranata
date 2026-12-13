import { AppError } from "../_shared/errors.ts";
import { createHandler } from "../_shared/handler.ts";

Deno.serve(createHandler({ handle: async (_input, userId) => {
  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !serviceKey) throw new AppError("SERVER_ERROR", 500);
  let response: Response;
  try {
    response = await fetch(`${url}/auth/v1/admin/users/${encodeURIComponent(userId)}`, { method: "DELETE", headers: { apikey: serviceKey, authorization: `Bearer ${serviceKey}` }, signal: AbortSignal.timeout(10000) });
  } catch { throw new AppError("AI_UNAVAILABLE", 503); }
  if (!response.ok) throw new AppError("SERVER_ERROR", 502);
  return { ok: true };
} }));
