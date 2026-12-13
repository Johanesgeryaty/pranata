import { assertEquals } from "jsr:@std/assert@1.0.14";
import { chatAnswerSchema } from "../_shared/schemas.ts";
import fixture from "./fixtures/chat_answer.json" with { type: "json" };
import { flagUnsupportedLegalClaims } from "../_shared/legal/regulations.ts";

Deno.test("fixture ChatAnswer sesuai skema", () => {
  assertEquals(chatAnswerSchema.safeParse(fixture).success, true);
});

Deno.test("rujukan hukum yang tidak ada di konteks menurunkan confidence", () => {
  const answer = { confidence: "high" as const, disclaimer: "Informasi awal.", sources: [{ name: "UU Nomor 99 Tahun 2099", note: "rujukan" }] };
  const safe = flagUnsupportedLegalClaims(answer, "");
  assertEquals(safe.confidence, "low");
});
