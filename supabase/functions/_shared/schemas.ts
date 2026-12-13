import { z } from "npm:zod@3.24.2";

const category = z.enum([
  "ketenagakerjaan",
  "pinjol_utang",
  "agraria_waris",
  "penipuan_digital",
  "perlindungan_konsumen",
  "perjanjian",
  "lainnya",
]);
const confidence = z.enum(["high", "medium", "low"]);
export const chatAnswerSchema = z.object({
  outOfScope: z.boolean(),
  category,
  sessionTitle: z.string(),
  empathy: z.string(),
  clarifyingQuestions: z.array(z.string()),
  steps: z.array(
    z.object({
      title: z.string(),
      body: z.string(),
      legalBasis: z.string().nullable().optional(),
    }),
  ),
  letterOffer: z.object({
    type: z.string(),
    label: z.string(),
    prefill: z.record(z.unknown()),
  }).nullable().optional(),
  followUps: z.array(z.string()),
  sources: z.array(z.object({ name: z.string(), note: z.string() })),
  confidence,
  referral: z.string().nullable().optional(),
  disclaimer: z.string(),
});
export const documentAnalysisSchema = z.object({
  documentType: z.enum([
    "perjanjian_pinjaman",
    "kontrak_kerja",
    "somasi",
    "surat_kuasa",
    "lainnya",
    "bukan_dokumen_hukum",
  ]),
  category: z.string(),
  title: z.string(),
  indicatorSummary: z.object({
    danger: z.number().int().nonnegative(),
    warning: z.number().int().nonnegative(),
    safe: z.number().int().nonnegative(),
  }),
  findings: z.array(z.object({
    level: z.enum(["danger", "warning", "safe"]),
    title: z.string(),
    clauseQuote: z.string(),
    explanation: z.string(),
    legalBasis: z.string().nullable().optional(),
    recommendation: z.string().nullable().optional(),
  })),
  keyPoints: z.array(
    z.object({
      title: z.string(),
      body: z.string(),
      callout: z.string().nullable().optional(),
    }),
  ).length(2),
  recommendations: z.array(z.string()),
  unreadableParts: z.array(z.string()),
  confidence,
  needsLawyer: z.boolean(),
  disclaimer: z.string(),
});
export const polishLetterSchema = z.object({
  polishedStory: z.string(),
  economicStatusSuggestion: z.string().nullable().optional(),
  missingInfo: z.array(z.string()),
});
export const chatDocumentContextSchema = z.object({
  title: z.string().min(1).max(120),
  category: z.string().min(1).max(80),
  findings: z.array(
    z.object({
      title: z.string().min(1).max(120),
      explanation: z.string().min(1).max(300),
      regulationId: z.string().min(1).max(80).optional(),
    }).strict(),
  ).max(8),
}).strict();
export const chatRequestSchema = z.object({
  messages: z.array(
    z.object({
      role: z.enum(["user", "assistant"]),
      text: z.string().min(1).max(2000),
    }),
  ).min(1).max(40),
  docContext: chatDocumentContextSchema.optional(),
});
export const documentRequestSchema = z.object({
  fileBase64: z.string().min(1),
  mimeType: z.enum(["image/jpeg", "image/png", "application/pdf"]),
  hint: z.string().max(500).optional(),
});
export const polishRequestSchema = z.object({
  letterType: z.string().min(1).max(100),
  facts: z.record(z.unknown()),
  rawStory: z.string().min(1).max(12000),
});

export const chatResponseSchema = {
  type: "OBJECT",
  properties: {
    outOfScope: { type: "BOOLEAN" },
    category: {
      type: "STRING",
      enum: [
        "ketenagakerjaan",
        "pinjol_utang",
        "agraria_waris",
        "penipuan_digital",
        "perlindungan_konsumen",
        "perjanjian",
        "lainnya",
      ],
    },
    sessionTitle: { type: "STRING" },
    empathy: { type: "STRING" },
    clarifyingQuestions: { type: "ARRAY", items: { type: "STRING" } },
    steps: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        properties: {
          title: { type: "STRING" },
          body: { type: "STRING" },
          legalBasis: { type: "STRING", nullable: true },
        },
        required: ["title", "body"],
      },
    },
    letterOffer: {
      type: "OBJECT",
      nullable: true,
      properties: {
        type: { type: "STRING" },
        label: { type: "STRING" },
        prefill: { type: "OBJECT" },
      },
      required: ["type", "label", "prefill"],
    },
    followUps: { type: "ARRAY", items: { type: "STRING" } },
    sources: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        properties: { name: { type: "STRING" }, note: { type: "STRING" } },
        required: ["name", "note"],
      },
    },
    confidence: { type: "STRING", enum: ["high", "medium", "low"] },
    referral: { type: "STRING", nullable: true },
    disclaimer: { type: "STRING" },
  },
  required: [
    "outOfScope",
    "category",
    "sessionTitle",
    "empathy",
    "clarifyingQuestions",
    "steps",
    "followUps",
    "sources",
    "confidence",
    "disclaimer",
  ],
};
export const documentResponseSchema = {
  type: "OBJECT",
  properties: {
    documentType: {
      type: "STRING",
      enum: [
        "perjanjian_pinjaman",
        "kontrak_kerja",
        "somasi",
        "surat_kuasa",
        "lainnya",
        "bukan_dokumen_hukum",
      ],
    },
    category: { type: "STRING" },
    title: { type: "STRING" },
    indicatorSummary: {
      type: "OBJECT",
      properties: {
        danger: { type: "INTEGER" },
        warning: { type: "INTEGER" },
        safe: { type: "INTEGER" },
      },
      required: ["danger", "warning", "safe"],
    },
    findings: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        properties: {
          level: { type: "STRING", enum: ["danger", "warning", "safe"] },
          title: { type: "STRING" },
          clauseQuote: { type: "STRING" },
          explanation: { type: "STRING" },
          legalBasis: { type: "STRING", nullable: true },
          recommendation: { type: "STRING", nullable: true },
        },
        required: ["level", "title", "clauseQuote", "explanation"],
      },
    },
    keyPoints: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        properties: {
          title: { type: "STRING" },
          body: { type: "STRING" },
          callout: { type: "STRING", nullable: true },
        },
        required: ["title", "body"],
      },
    },
    recommendations: { type: "ARRAY", items: { type: "STRING" } },
    unreadableParts: { type: "ARRAY", items: { type: "STRING" } },
    confidence: { type: "STRING", enum: ["high", "medium", "low"] },
    needsLawyer: { type: "BOOLEAN" },
    disclaimer: { type: "STRING" },
  },
  required: [
    "documentType",
    "category",
    "title",
    "indicatorSummary",
    "findings",
    "keyPoints",
    "recommendations",
    "unreadableParts",
    "confidence",
    "needsLawyer",
    "disclaimer",
  ],
};
export const polishResponseSchema = {
  type: "OBJECT",
  properties: {
    polishedStory: { type: "STRING" },
    economicStatusSuggestion: { type: "STRING", nullable: true },
    missingInfo: { type: "ARRAY", items: { type: "STRING" } },
  },
  required: ["polishedStory", "missingInfo"],
};
