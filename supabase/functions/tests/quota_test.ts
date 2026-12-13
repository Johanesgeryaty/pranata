import { assertEquals } from "jsr:@std/assert@1.0.14";
import { reserveQuota, type QuotaKind, type QuotaStore } from "../_shared/quota.ts";
import { AppError } from "../_shared/errors.ts";

class FakeQuotaStore implements QuotaStore {
  constructor(private result: "allowed" | "user_quota" | "global_quota") {}
  async consume(_userId: string, _kind: QuotaKind, _userLimit: number, _globalLimit?: number) { return await Promise.resolve(this.result); }
}

Deno.test("kuota mengizinkan reservasi ketika belum habis", async () => {
  await reserveQuota("00000000-0000-4000-8000-000000000001", "chat", new FakeQuotaStore("allowed"));
});

Deno.test("kuota pengguna menghasilkan QUOTA_USER", async () => {
  try {
    await reserveQuota("00000000-0000-4000-8000-000000000001", "chat", new FakeQuotaStore("user_quota"));
    throw new Error("seharusnya ditolak");
  } catch (error) { assertEquals((error as AppError).code, "QUOTA_USER"); }
});

Deno.test("kuota agregat menghasilkan QUOTA_GLOBAL", async () => {
  Deno.env.set("GEMINI_GLOBAL_DAILY_LIMIT", "120");
  try {
    try {
      await reserveQuota("00000000-0000-4000-8000-000000000001", "chat", new FakeQuotaStore("global_quota"));
      throw new Error("seharusnya ditolak");
    } catch (error) { assertEquals((error as AppError).code, "QUOTA_GLOBAL"); }
  } finally { Deno.env.delete("GEMINI_GLOBAL_DAILY_LIMIT"); }
});
