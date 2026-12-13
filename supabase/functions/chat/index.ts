import {
  chatAnswerSchema,
  chatRequestSchema,
  chatResponseSchema,
} from "../_shared/schemas.ts";
import { generateJson } from "../_shared/gemini.ts";
import {
  categoryForText,
  flagUnsupportedLegalClaims,
  regulationContext,
} from "../_shared/legal/regulations.ts";
import { chatPrompt } from "../_shared/prompts/chat.ts";
import { createHandler } from "../_shared/handler.ts";
import { AppError } from "../_shared/errors.ts";

Deno.serve(
  createHandler({
    quota: "chat",
    maxBodyBytes: 128 * 1024,
    validate: (input) => {
      const parsed = chatRequestSchema.safeParse(input);
      if (!parsed.success) throw new AppError("BAD_REQUEST", 400);
      return parsed.data;
    },
    handle: async (input) => {
      const text = input.messages.map((message) =>
        `${message.role}: ${message.text}`
      ).join("\n");
      const category = categoryForText(text);
      const context = regulationContext(category);
      const userData = {
        messages: input.messages,
        ...(input.docContext ? { docContext: input.docContext } : {}),
      };
      const answer = await generateJson({
        systemPrompt: chatPrompt(context),
        userText: JSON.stringify(userData),
        responseSchema: chatResponseSchema,
        temperature: 0.5,
      });
      const validated = chatAnswerSchema.safeParse(answer);
      if (!validated.success) throw new AppError("AI_BAD_OUTPUT", 502);
      return flagUnsupportedLegalClaims(validated.data, context);
    },
  }),
);
