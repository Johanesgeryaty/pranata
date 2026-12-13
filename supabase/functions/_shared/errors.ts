export type ErrorCode = "UNAUTHORIZED" | "BAD_REQUEST" | "PAYLOAD_TOO_LARGE" | "QUOTA_USER" | "QUOTA_GLOBAL" | "AI_BAD_OUTPUT" | "AI_UNAVAILABLE" | "TIMEOUT" | "SERVER_ERROR";

const messages: Record<ErrorCode, string> = {
  UNAUTHORIZED: "Silakan masuk kembali untuk melanjutkan.",
  BAD_REQUEST: "Data yang dikirim belum sesuai. Periksa kembali lalu coba lagi.",
  PAYLOAD_TOO_LARGE: "Ukuran data terlalu besar. Silakan pilih berkas yang lebih kecil.",
  QUOTA_USER: "Batas penggunaan harian Anda sudah tercapai. Silakan coba lagi besok.",
  QUOTA_GLOBAL: "Layanan sedang ramai. Silakan coba lagi nanti.",
  AI_BAD_OUTPUT: "Jawaban belum dapat diproses dengan baik. Silakan coba lagi.",
  AI_UNAVAILABLE: "Layanan sementara tidak tersedia. Silakan coba lagi nanti.",
  TIMEOUT: "Permintaan terlalu lama diproses. Silakan coba lagi.",
  SERVER_ERROR: "Terjadi kendala. Silakan coba lagi nanti.",
};

export class AppError extends Error {
  constructor(readonly code: ErrorCode, readonly status = 400) {
    super(messages[code]);
    this.name = "AppError";
  }
  toJSON() { return { error: { code: this.code, message: this.message } }; }
}

export function asAppError(error: unknown): AppError {
  return error instanceof AppError ? error : new AppError("SERVER_ERROR", 500);
}
