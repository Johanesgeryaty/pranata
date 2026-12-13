import regulations from "./regulations.json" with { type: "json" };

export interface Regulation { id: string; name: string; short: string; topic: string[]; verified_at: string | null; source_url: string; reviewer: string | null; status: "draft" | "reviewed" | "rejected" }
const entries = regulations as Regulation[];

export function regulationsFor(category: string, limit = 4): Regulation[] {
  return entries.filter((entry) => entry.status === "reviewed" && entry.topic.includes(category)).slice(0, limit);
}
export function regulationContext(category: string): string {
  return regulationsFor(category).map(({ name, short, source_url }) => `${name}: ${short}\nSumber: ${source_url}`).join("\n\n");
}

export function flagUnsupportedLegalClaims<T extends { confidence: "high" | "medium" | "low"; disclaimer: string }>(answer: T, context: string): T {
  const text = JSON.stringify(answer);
  const claims = text.match(/\b(?:UU|undang[- ]undang|pasal|PP|POJK|perpres|permen|perma)\s*(?:no\.?\s*)?\d+[\w./-]*|\b\d{4}\b|\b\d+(?:[.,]\d+)?\s?(?:%|persen|hari|bulan|tahun|rupiah|juta|miliar)\b/gi) ?? [];
  const normalizedContext = context.toLocaleLowerCase("id-ID");
  const unsupported = claims.some((claim) => !normalizedContext.includes(claim.toLocaleLowerCase("id-ID")));
  if (!unsupported) return answer;
  return {
    ...answer,
    confidence: "low",
    disclaimer: `${answer.disclaimer} Rujukan atau angka hukum perlu diverifikasi ke sumber resmi.`,
  };
}

export function categoryForText(text: string): string {
  const value = text.toLocaleLowerCase("id-ID");
  if (/phk|pesangon|upah|gaji|kerja|disnaker|karyawan/.test(value)) return "ketenagakerjaan";
  if (/pinjol|pinjaman|utang|utang|penagih|bunga|ojk/.test(value)) return "pinjol_utang";
  if (/tanah|waris|warisan|agraria|sertifikat/.test(value)) return "agraria_waris";
  if (/penipuan|scam|phishing|transaksi digital|akun diretas/.test(value)) return "penipuan_digital";
  if (/konsumen|belanja|barang|pengembalian|garansi/.test(value)) return "perlindungan_konsumen";
  if (/kontrak|perjanjian|surat kuasa|somasi/.test(value)) return "perjanjian";
  return "lainnya";
}
