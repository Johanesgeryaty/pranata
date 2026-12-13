import { documentRequestSchema, documentAnalysisSchema, documentResponseSchema } from "../_shared/schemas.ts";
import { generateJson } from "../_shared/gemini.ts";
import { makeDocumentPart } from "../_shared/ocr.ts";
import { categoryForText, flagUnsupportedLegalClaims, regulationContext } from "../_shared/legal/regulations.ts";
import { documentPrompt } from "../_shared/prompts/document.ts";
import { createHandler } from "../_shared/handler.ts";
import { AppError } from "../_shared/errors.ts";

Deno.serve(createHandler({ quota: "document", maxBodyBytes: 6 * 1024 * 1024,
  validate: (input) => {
    const parsed = documentRequestSchema.safeParse(input);
    if (!parsed.success) throw new AppError("BAD_REQUEST", 400);
    return parsed.data;
  },
  handle: async (input) => {
  const part = makeDocumentPart(input.fileBase64, input.mimeType);
  const context = regulationContext(categoryForText(input.hint ?? ""));
  const result = await generateJson({ systemPrompt: documentPrompt(context), userText: JSON.stringify({ hint: input.hint ?? null }), parts: [part], responseSchema: documentResponseSchema });
  const validated = documentAnalysisSchema.safeParse(result);
  if (!validated.success) throw new AppError("AI_BAD_OUTPUT", 502);
  return flagUnsupportedLegalClaims(validated.data, context);
} }));
