import { AppError } from "./errors.ts";

export interface AuthUser { id: string; email?: string }

/** Ask Supabase Auth to validate the bearer token; the anon key alone cannot authenticate a user. */
export async function requireUser(request: Request, fetcher: typeof fetch = fetch): Promise<AuthUser> {
  const authorization = request.headers.get("authorization");
  if (!authorization?.startsWith("Bearer ") || authorization.length < 20) {
    throw new AppError("UNAUTHORIZED", 401);
  }
  const url = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  if (!url || !anonKey) throw new AppError("SERVER_ERROR", 500);
  let response: Response;
  try {
    response = await fetcher(`${url}/auth/v1/user`, {
      headers: { apikey: anonKey, authorization },
      signal: AbortSignal.timeout(8000),
    });
  } catch { throw new AppError("UNAUTHORIZED", 401); }
  if (!response.ok) throw new AppError("UNAUTHORIZED", 401);
  const user = await response.json().catch(() => null) as AuthUser | null;
  if (!user || typeof user.id !== "string" || !/^[0-9a-f-]{36}$/i.test(user.id)) {
    throw new AppError("UNAUTHORIZED", 401);
  }
  return user;
}
