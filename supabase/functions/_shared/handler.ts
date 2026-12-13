import { AppError, asAppError } from "./errors.ts";
import { jsonResponse, preflight } from "./cors.ts";
import { requireUser } from "./auth.ts";
import { reserveQuota, type QuotaKind } from "./quota.ts";

export function createHandler<T>(options: { quota?: QuotaKind; maxBodyBytes?: number; validate?: (input: unknown) => T; handle: (data: T, userId: string) => Promise<unknown> }) {
  return async (request: Request): Promise<Response> => {
    const optionsResponse = preflight(request);
    if (optionsResponse) return optionsResponse;
    try {
      if (request.method !== "POST") return jsonResponse({ error: { code: "BAD_REQUEST", message: "Metode permintaan tidak didukung." } }, 405);
      const user = await requireUser(request);
      const maxBytes = options.maxBodyBytes ?? 512 * 1024;
      if (!request.body) throw new AppError("BAD_REQUEST", 400);
      const reader = request.body.getReader();
      const chunks: Uint8Array[] = [];
      let totalBytes = 0;
      while (true) {
        const { done, value } = await reader.read();
        if (done) break;
        totalBytes += value.byteLength;
        if (totalBytes > maxBytes) {
          await reader.cancel();
          throw new AppError("PAYLOAD_TOO_LARGE", 413);
        }
        chunks.push(value);
      }
      const raw = new TextDecoder().decode(chunks.reduce((buffer, chunk) => {
        const combined = new Uint8Array(buffer.length + chunk.length);
        combined.set(buffer);
        combined.set(chunk, buffer.length);
        return combined;
      }, new Uint8Array()));
      let decoded: unknown;
      try { decoded = JSON.parse(raw); } catch { throw new AppError("BAD_REQUEST", 400); }
      const data = options.validate ? options.validate(decoded) : decoded as T;
      if (options.quota) await reserveQuota(user.id, options.quota);
      return jsonResponse(await options.handle(data, user.id));
    } catch (error) {
      const appError = asAppError(error);
      return jsonResponse(appError.toJSON(), appError.status);
    }
  };
}
