import type { GeminiPart } from "./gemini.ts";
import { AppError } from "./errors.ts";

const MAX_BYTES = 4 * 1024 * 1024;
export function makeDocumentPart(fileBase64: string, mimeType: string): GeminiPart {
  if ((Deno.env.get("OCR_PROVIDER") ?? "gemini") !== "gemini") throw new AppError("SERVER_ERROR", 500);
  if (!( ["image/jpeg", "image/png", "application/pdf"] as string[]).includes(mimeType)) throw new AppError("BAD_REQUEST", 400);
  const normalized = fileBase64.replace(/^data:[^,]+,/, "");
  if (!/^[A-Za-z0-9+/]+={0,2}$/.test(normalized)) throw new AppError("BAD_REQUEST", 400);
  const decodedLength = Math.floor(normalized.length * 3 / 4) - (normalized.endsWith("==") ? 2 : normalized.endsWith("=") ? 1 : 0);
  if (decodedLength > MAX_BYTES) throw new AppError("PAYLOAD_TOO_LARGE", 413);
  return { inlineData: { mimeType, data: normalized } };
}
