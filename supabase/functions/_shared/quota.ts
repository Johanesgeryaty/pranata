import { AppError } from "./errors.ts";

export type QuotaKind = "chat" | "document" | "polish";
const column: Record<QuotaKind, string> = {
  chat: "chat_count",
  document: "doc_count",
  polish: "polish_count",
};
const limitEnv: Record<QuotaKind, string> = {
  chat: "CHAT_DAILY_LIMIT",
  document: "DOCUMENT_DAILY_LIMIT",
  polish: "POLISH_DAILY_LIMIT",
};
const defaults: Record<QuotaKind, number> = {
  chat: 40,
  document: 6,
  polish: 15,
};

export interface QuotaStore {
  consume(
    userId: string,
    kind: QuotaKind,
    userLimit: number,
    globalLimit?: number,
  ): Promise<"allowed" | "user_quota" | "global_quota">;
}

/** Supabase REST store; RPC migration keeps concurrent per-user and optional global reservations atomic. */
export class SupabaseQuotaStore implements QuotaStore {
  constructor(
    private readonly baseUrl: string,
    private readonly serviceKey: string,
    private readonly fetcher: typeof fetch = fetch,
  ) {}
  async consume(
    userId: string,
    kind: QuotaKind,
    userLimit: number,
    globalLimit?: number,
  ): Promise<"allowed" | "user_quota" | "global_quota"> {
    const response = await this.fetcher(
      `${this.baseUrl}/rest/v1/rpc/consume_usage_quota`,
      {
        method: "POST",
        headers: {
          apikey: this.serviceKey,
          authorization: `Bearer ${this.serviceKey}`,
          "content-type": "application/json",
        },
        body: JSON.stringify({
          p_user_id: userId,
          p_counter: column[kind],
          p_user_limit: userLimit,
          p_global_limit: globalLimit ?? null,
        }),
        signal: AbortSignal.timeout(8000),
      },
    );
    if (!response.ok) throw new AppError("SERVER_ERROR", 500);
    return await response.json() as "allowed" | "user_quota" | "global_quota";
  }
}

function positiveLimit(
  value: string | undefined,
  fallback?: number,
): number | undefined {
  if (value === undefined || value.trim() === "") return fallback;
  const parsed = Number(value);
  if (!Number.isSafeInteger(parsed) || parsed < 1) {
    throw new AppError("SERVER_ERROR", 500);
  }
  return parsed;
}

export async function reserveQuota(
  userId: string,
  kind: QuotaKind,
  store?: QuotaStore,
): Promise<void> {
  const userLimit = positiveLimit(
    Deno.env.get(limitEnv[kind]),
    defaults[kind],
  )!;
  const globalLimit = positiveLimit(Deno.env.get("GEMINI_GLOBAL_DAILY_LIMIT"));
  let quotaStore = store;
  if (!quotaStore) {
    const url = Deno.env.get("SUPABASE_URL");
    const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!url || !key) throw new AppError("SERVER_ERROR", 500);
    quotaStore = new SupabaseQuotaStore(url, key);
  }
  const result = await quotaStore.consume(userId, kind, userLimit, globalLimit);
  if (result === "user_quota") throw new AppError("QUOTA_USER", 429);
  if (result === "global_quota") throw new AppError("QUOTA_GLOBAL", 429);
  if (result !== "allowed") throw new AppError("SERVER_ERROR", 500);
}
