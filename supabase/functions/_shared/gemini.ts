import { AppError } from "./errors.ts";

export interface GeminiPart { text?: string; inlineData?: { mimeType: string; data: string } }
export interface GenerateOptions { systemPrompt: string; userText?: string; parts?: GeminiPart[]; responseSchema: unknown; temperature?: number }

export async function generateJson<T>(options: GenerateOptions, fetcher: typeof fetch = fetch): Promise<T> {
  const apiKey = Deno.env.get("GEMINI_API_KEY");
  const model = Deno.env.get("GEMINI_MODEL");
  if (!apiKey || !model) throw new AppError("SERVER_ERROR", 500);
  const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent?key=${encodeURIComponent(apiKey)}`;
  const deadline = AbortSignal.timeout(55_000);
  for (let attempt = 0; attempt < 2; attempt++) {
    let response: Response;
    try {
      response = await fetcher(endpoint, {
        method: "POST", headers: { "content-type": "application/json" }, signal: deadline,
        body: JSON.stringify({ systemInstruction: { parts: [{ text: options.systemPrompt }] }, contents: [{ role: "user", parts: [{ text: options.userText ?? "Proses permintaan berikut sesuai instruksi." }, ...(options.parts ?? [])] }], generationConfig: { temperature: options.temperature ?? 0.3, responseMimeType: "application/json", responseSchema: options.responseSchema }, safetySettings: ["HARM_CATEGORY_HARASSMENT", "HARM_CATEGORY_HATE_SPEECH", "HARM_CATEGORY_SEXUALLY_EXPLICIT", "HARM_CATEGORY_DANGEROUS_CONTENT"].map((category) => ({ category, threshold: "BLOCK_MEDIUM_AND_ABOVE" })) }),
      });
    } catch (error) {
      if (error instanceof DOMException && error.name === "TimeoutError") throw new AppError("TIMEOUT", 504);
      throw new AppError("AI_UNAVAILABLE", 503);
    }
    if (response.status === 429) {
      if (attempt === 0) {
        await new Promise((resolve) => setTimeout(resolve, 250));
        continue;
      }
      throw new AppError("QUOTA_GLOBAL", 429);
    }
    if (!response.ok) throw new AppError("AI_UNAVAILABLE", 503);
    const data = await response.json().catch(() => null);
    const candidate = data?.candidates?.[0];
    if (candidate?.finishReason === "SAFETY") throw new AppError("AI_BAD_OUTPUT", 422);
    const text = candidate?.content?.parts?.map((part: { text?: string }) => part.text ?? "").join("");
    try { return JSON.parse(text) as T; } catch {
      if (attempt === 1) throw new AppError("AI_BAD_OUTPUT", 502);
      options.systemPrompt += "\nPerbaiki format: kembalikan hanya JSON valid yang persis sesuai skema.";
    }
  }
  throw new AppError("AI_BAD_OUTPUT", 502);
}
