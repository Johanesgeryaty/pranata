import { polishRequestSchema, polishLetterSchema, polishResponseSchema } from "../_shared/schemas.ts";
import { generateJson } from "../_shared/gemini.ts";
import { polishLetterPrompt } from "../_shared/prompts/polish_letter.ts";
import { createHandler } from "../_shared/handler.ts";
import { AppError } from "../_shared/errors.ts";

Deno.serve(createHandler({ quota: "polish", maxBodyBytes: 32 * 1024,
  validate: (input) => {
    const parsed = polishRequestSchema.safeParse(input);
    if (!parsed.success) throw new AppError("BAD_REQUEST", 400);
    return parsed.data;
  },
  handle: async (input) => {
  const result = await generateJson({ systemPrompt: polishLetterPrompt(), userText: JSON.stringify({ letterType: input.letterType, facts: input.facts, rawStory: input.rawStory }), responseSchema: polishResponseSchema, temperature: 0.3 });
  const validated = polishLetterSchema.safeParse(result);
  if (!validated.success) throw new AppError("AI_BAD_OUTPUT", 502);
  return validated.data;
} }));
