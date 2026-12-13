import { assertEquals } from "jsr:@std/assert@1.0.14";
import { chatAnswerSchema, chatRequestSchema } from "../_shared/schemas.ts";
import fixture from "./fixtures/chat_answer.json" with { type: "json" };
import { flagUnsupportedLegalClaims } from "../_shared/legal/regulations.ts";
import { chatPrompt } from "../_shared/prompts/chat.ts";
import noBipartiteFixture from "./fixtures/chat_answer_no_bipartite.json" with {
  type: "json",
};
import documentContextFixture from "./fixtures/chat_doc_context.json" with {
  type: "json",
};

Deno.test("fixture ChatAnswer sesuai skema", () => {
  assertEquals(chatAnswerSchema.safeParse(fixture).success, true);
  assertEquals(chatAnswerSchema.safeParse(noBipartiteFixture).success, true);
  assertEquals(fixture.letterOffer?.prefill.invitedPartyName, "Pemilik tanah");
  assertEquals(noBipartiteFixture.letterOffer, null);
});

Deno.test("docContext terstruktur diterima dan dibatasi", () => {
  const request = {
    messages: [{ role: "user", text: "Apa risiko dokumen ini?" }],
    docContext: documentContextFixture,
  };
  assertEquals(chatRequestSchema.safeParse(request).success, true);
  assertEquals(
    chatRequestSchema.safeParse({
      ...request,
      docContext: { ...documentContextFixture, rawText: "isi dokumen" },
    }).success,
    false,
  );
  assertEquals(
    chatRequestSchema.safeParse({
      ...request,
      docContext: {
        ...documentContextFixture,
        findings: Array.from(
          { length: 9 },
          () => documentContextFixture.findings[0],
        ),
      },
    }).success,
    false,
  );
  assertEquals(
    chatRequestSchema.safeParse({
      ...request,
      docContext: {
        ...documentContextFixture,
        title: "x".repeat(121),
      },
    }).success,
    false,
  );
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

Deno.test("prompt memakai konteks dokumen sebagai data tidak tepercaya", () => {
  const prompt = chatPrompt("");
  assertEquals(prompt.includes("DATA DOKUMEN TIDAK TEPERCAYA"), true);
  assertEquals(
    prompt.includes("jangan menyatakan telah melihat dokumen"),
    true,
  );
  assertEquals(prompt.includes("regulationId hanya penanda internal"), true);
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
