import { assertEquals } from "jsr:@std/assert@1.0.14";
import { chatAnswerSchema } from "../_shared/schemas.ts";
import fixture from "./fixtures/chat_answer.json" with { type: "json" };
import { flagUnsupportedLegalClaims } from "../_shared/legal/regulations.ts";
import { chatPrompt } from "../_shared/prompts/chat.ts";
import noBipartiteFixture from "./fixtures/chat_answer_no_bipartite.json" with {
  type: "json",
};

Deno.test("fixture ChatAnswer sesuai skema", () => {
  assertEquals(chatAnswerSchema.safeParse(fixture).success, true);
  assertEquals(chatAnswerSchema.safeParse(noBipartiteFixture).success, true);
  assertEquals(fixture.letterOffer?.prefill.invitedPartyName, "Pemilik tanah");
  assertEquals(noBipartiteFixture.letterOffer, null);
});

Deno.test("prompt mengizinkan sengketa perdata yang dapat dirundingkan", () => {
  const prompt = chatPrompt("");
  assertEquals(prompt.includes("sengketa batas tanah"), true);
  assertEquals(prompt.includes('"Pemilik tanah"'), true);
  assertEquals(prompt.includes("utang yang masih bisa dinegosiasikan"), true);
});

Deno.test("prompt melarang tawaran Bipartit untuk risiko pidana dan keselamatan", () => {
  const prompt = chatPrompt("");
  for (
    const excluded of [
      "ancaman",
      "kekerasan",
      "dugaan tindak pidana",
      "penangkapan oleh polisi",
      "tuduhan palsu",
      "bahaya bagi pengguna",
    ]
  ) {
    assertEquals(
      prompt.includes(excluded),
      true,
      `kondisi belum tercantum: ${excluded}`,
    );
  }
  assertEquals(prompt.includes("Jangan mengisi letterOffer"), true);
  assertEquals(prompt.includes("arahkan ke LBH atau Posbakum"), true);
});

Deno.test("rujukan hukum yang tidak ada di konteks menurunkan confidence", () => {
  const answer = {
    confidence: "high" as const,
    disclaimer: "Informasi awal.",
    sources: [{ name: "UU Nomor 99 Tahun 2099", note: "rujukan" }],
  };
  const safe = flagUnsupportedLegalClaims(answer, "");
  assertEquals(safe.confidence, "low");
});
