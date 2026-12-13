# AGENTS.md — Pranata (Asisten Hukum Digital Berbasis AI)

> File ini adalah **pintu masuk utama** untuk agent AI (Claude Code, Cursor, Copilot, dll).
> Baca file ini PERTAMA, lalu baca dokumen di `docs/` sesuai tugas yang sedang dikerjakan.

## 1. Apa produk ini

**Pranata** adalah aplikasi mobile asisten hukum berbasis AI untuk **masyarakat awam hukum** di Indonesia.
Aplikasi membantu pengguna memahami masalah hukum sehari-hari dengan bahasa sederhana, memeriksa dokumen
(kontrak/perjanjian/somasi) untuk mendeteksi klausul berbahaya, dan menyusun draf surat resmi/pengaduan.

- Tagline UI: *"Bantuan Hukum Terbuka & Ramah"*
- Mendukung **SDG 16** (Peace, Justice and Strong Institutions), Target 16.3 — akses keadilan untuk semua.
- AI = **alat bantu informasi & edukasi**, BUKAN pengganti advokat. Ini prinsip yang tidak boleh dilanggar.

Konteks: proyek tugas mata kuliah Mobile Programming (Sistem Informasi, UBSI Tangerang, kelas 19.5A.03).
Kualitas kode & kejelasan dokumentasi dinilai, tetapi produk harus tetap aman dan jujur kepada pengguna.

## 2. Empat fitur / layar utama (sesuai mockup final)

| # | Tab | Fungsi singkat | Detail |
|---|-----|----------------|--------|
| 1 | **Beranda** | Hub layanan, pendampingan, daftar "Masalah yang Sering Dialami" | `docs/SCREENS.md` §1 |
| 2 | **Tanya AI** | Chat konsultasi dengan persona "Sahabat Keadilan" | `docs/SCREENS.md` §2 |
| 3 | **Cek Surat** | Foto/unggah dokumen → OCR → analisis klausul (merah/kuning/biru) | `docs/SCREENS.md` §3 |
| 4 | **Buat Surat** | Form 4 langkah → pratinjau draf → unduh PDF / cetak (**tanpa** tombol kirim WhatsApp) | `docs/SCREENS.md` §4 |

**Tampilan aplikasi** (sumber kebenaran visual) ada di `docs/design/app/` — satu tangkapan scroll-penuh per layar + bottom sheet pemilih file + **3 halaman Onboarding, Login, dan Daftar** (`06`–`10`).
**Alur masuk (di luar 4 tab):** Onboarding 3 halaman → Login / Daftar (email + kata sandi, atau Google) → Beranda. Detail: `docs/SCREENS.md` §0A.
Mockup awal dari laporan ada di `docs/design/mockup-awal/` (acuan sekunder; jika berbeda, `app/` menang).
Jangan mengubah desain tanpa persetujuan pemilik proyek. Bagian yang **belum didesain** (detail kasus, profil, Ganti Kata Sandi, state kosong, Langkah 2–4 Buat Surat)
dibuat minimal & selaras gaya — lalu laporkan ke pemilik proyek untuk disetujui.

## 3. Peta dokumen (baca sesuai kebutuhan)

| File | Isi | Baca kapan |
|------|-----|-----------|
| `docs/PRD.md` | Tujuan, persona, ruang lingkup, user story, acceptance criteria | Sebelum membuat/ubah fitur apa pun |
| `docs/DESIGN_SYSTEM.md` | Warna, tipografi, spacing, komponen UI, tone of voice | Sebelum menulis widget/UI |
| `docs/SCREENS.md` | Spesifikasi per layar: komponen, state, interaksi, data | Saat mengerjakan sebuah layar |
| `docs/ARCHITECTURE.md` | Stack, struktur folder, alur data, backend proxy, model data | Saat setup & menambah modul |
| `docs/AI_PROMPTS.md` | System prompt, skema JSON output Gemini, guardrail | Saat menyentuh fitur AI |
| `docs/SAFETY_AND_LEGAL.md` | Disclaimer, aturan konten hukum, privasi, daftar regulasi | Saat menulis teks hukum/AI/privasi |
| `docs/TASKS.md` | Roadmap bertahap + checklist | Untuk menentukan "kerjakan apa berikutnya" |

Jika menemui hal ambigu yang tidak dijawab dokumen ini → **tanyakan langsung kepada pemilik proyek** (jangan menebak diam-diam,
jangan membuat file daftar pertanyaan). Keputusan & asumsi yang sudah berlaku ada di §5.

## 4. Aturan emas (WAJIB dipatuhi)

1. **Jangan pernah menaruh API key (Gemini) di dalam kode app, aset, atau repo.**
   Semua panggilan AI/OCR lewat **Supabase Edge Functions** (lihat `docs/ARCHITECTURE.md`). Secret hanya di `supabase secrets` (tempat & cara mengisi kunci: `docs/SETUP_KEYS.md`; agent tidak diberi kunci asli).
   (Kunci `anon` Supabase di app memang publik — itu normal dan bukan pelanggaran.)
2. **Disclaimer wajib** tampil pada: Beranda (kotak di kartu "Catatan Penuh Kebaikan…", teks sesuai tampilan), setiap jawaban AI, hasil Cek Surat, pratinjau/unduhan surat, dan halaman Tentang (disclaimer panjang).
   Teks baku ada di `docs/SAFETY_AND_LEGAL.md` §2. Jangan dipersingkat atau dihapus. Pada jawaban AI, hasil Cek Surat, dan pratinjau surat disclaimer ini
   **tidak terlihat di tangkapan layar** — tetap tambahkan sebagai teks kecil selaras gaya (lihat `docs/SCREENS.md`).
3. **Jangan hardcode fakta hukum** (angka denda, batas bunga, nomor pasal, besaran pesangon) di UI atau prompt secara
   diam-diam. Taruh di data terkonfigurasi dengan field `verified_at` & `source_url`: regulasi di `supabase/functions/_shared/legal/regulations.json` (sumber utama; app memakai salinan hasil sync), kontak & template di `assets/legal/`. Lihat `docs/ARCHITECTURE.md` §3.2.
   Contoh di mockup (bunga 0,3%/hari, UU 16/2011) hanyalah **contoh ilustrasi** sampai diverifikasi.
4. **AI tidak boleh mengarang pasal/UU.** Jika tidak yakin, AI harus bilang tidak yakin dan menyarankan LBH/Posbakum.
   Lihat guardrail di `docs/AI_PROMPTS.md`.
5. **Bahasa UI: Bahasa Indonesia awam**, hangat, tanpa jargon. Jika istilah hukum harus muncul, beri penjelasan singkat.
6. **Privasi dulu:** minimalkan data yang dikirim/disimpan; jangan log isi dokumen/chat pengguna di server; jangan klaim
   "terenkripsi" di UI kecuali memang diimplementasikan (HTTPS + enkripsi at-rest lokal). Lihat `SAFETY_AND_LEGAL.md`.
7. **Aksesibilitas** (target pengguna termasuk usia 55+): font ≥ 14sp body, target sentuh ≥ 48dp, kontras WCAG AA,
   jangan mengandalkan warna saja (lampu merah/kuning/biru harus punya ikon + label teks).
8. **Jangan tambah fitur di luar PRD.** Punya usulan? Sampaikan ke pemilik proyek, jangan langsung dikerjakan.
9. Setiap perubahan besar: update dokumen terkait di `docs/` dalam PR/commit yang sama.
10. **Data akun** (nama, email, kata sandi) adalah data pribadi: minimalkan, jangan di-log, **jangan dikirim ke Gemini/prompt**, kata sandi hanya ditangani Supabase Auth (jangan pernah disimpan/di-log di app). Lihat `SAFETY_AND_LEGAL.md` §4.
11. **Proyek ini berjalan di free plan.** Jangan menambah layanan berbayar / yang wajib kartu kredit; hemat panggilan AI
    (kompres gambar, kuota per pengguna, batasi konteks). Detail & batas di `docs/ARCHITECTURE.md` §9.

## 5. Keputusan & asumsi yang berlaku

### Keputusan (dikonfirmasi pemilik proyek)
- **Mobile:** Flutter (Dart) — Android dulu. Material 3, `go_router`, `flutter_riverpod`.
- **Semua dalam free plan** (tanpa biaya, idealnya tanpa kartu kredit).
- **Backend:** **Supabase Free** — Edge Functions (proxy Gemini) + **Supabase Auth (email + kata sandi & Google)** + Postgres (kuota, profil). *Bukan Firebase*, karena Cloud Functions tidak tersedia di Spark/gratis. Alasan lengkap: `ARCHITECTURE.md` §10.
- **AI:** Gemini API (free tier) — teks, dokumen PDF, gambar, structured JSON.
- **OCR:** default `gemini` (multimodal, satu panggilan bersama analisis). **Tidak memakai Google Cloud Vision** (keputusan pemilik proyek; butuh billing). `mlkit` (di perangkat) hanya alternatif opsional.
- **Penyimpanan lokal:** `drift` (SQLite) untuk riwayat; `flutter_secure_storage` untuk data kecil sensitif.
- **PDF surat:** `pdf` + `printing` (unduh/simpan & cetak). **Tidak ada fitur kirim surat via WhatsApp** — tidak ada di tampilan final; jangan menambahkannya.
- **Peninjauan:** seorang **praktisi hukum akan meninjau aplikasi sebelum dipakai** (dikonfirmasi pemilik proyek). Lihat `SAFETY_AND_LEGAL.md` §8.

### Asumsi sementara (pemilik proyek belum menjawab — kerjakan dengan ini, lalu laporkan)
| # | Asumsi | Dampak |
|---|--------|--------|
| A1 | **Aplikasi punya login** (dikonfirmasi): email + kata sandi dan Google via Supabase Auth (**tanpa Facebook** — K14). Login **wajib** (tanpa mode tamu); onboarding tampil sekali dan "Lewati" menuju Login; **verifikasi email tidak wajib** (demo); **tanpa Tanggal Lahir**; **ganti kata sandi tanpa email** (email + sandi lama + sandi baru). Riwayat chat/dokumen/surat tetap **lokal, dipisah per akun** (tanpa sinkron antarperangkat). Ikon profil → halaman Profil (riwayat, pengaturan, **Keluar**, hapus akun) | Rincian: `docs/CROSSCHECK.md` (K5–K11, K14) |
| A2 | **Buat Surat punya 4 langkah** (tampilan: "Langkah 1 dari 4 · 25% Selesai"). Usulan isi: Langkah 2 = Detail tambahan sesuai jenis surat (kota, field khusus); Langkah 3 = Periksa & edit surat; Langkah 4 = Unduh PDF / Cetak (tanpa kirim WhatsApp). Tampilan hanya menunjukkan Langkah 1 + pratinjau | Desain visual Langkah 2–4 dibuat minimal |
| A3 | Surat Bipartit tersedia sebagai kartu kelima di daftar "Pilih Jenis Surat" setelah Surat Kuasa Dokumen Keluarga; tawaran Tanya AI tetap membuka jenis yang sama dan dapat membawa `prefill` | Tangkapan `04-buat-surat-full.png` masih menampilkan 4 kartu; lihat keputusan K17 di `docs/CROSSCHECK.md` |
| A4 | Tanggal surat = hari ini; kota diisi pengguna di Langkah 2 (mockup menampilkan "Jakarta" statis) | |
| A5 | Teks klaim di UI yang berisiko ("Sah Hukum", "dienkripsi", angka hukum contoh) **ditandai untuk ditinjau praktisi hukum** (`SAFETY_AND_LEGAL.md` §5 & §8). Selama belum ditinjau, pakai versi aman yang disarankan; praktisi memutuskan teks akhir | Teks akhir menunggu hasil tinjauan |
| A6 | **Tidak ada input suara/mikrofon** — tangkapan `04` sudah diperbarui (kalimat mikrofon diganti kalimat penenang). Semua tangkapan `app/` kini sesuai keputusan | Status: `docs/CROSSCHECK.md` §B |

> Jika asumsi berubah, update bagian ini dan dokumen terkait.

## 6. Cara kerja yang diharapkan dari agent

1. Baca `AGENTS.md` + dokumen relevan. Jika tugas ambigu dan tidak terjawab di dokumen, tanya pemilik proyek langsung.
2. Kerjakan **per fase** di `docs/TASKS.md`; jangan loncat ke fitur AI sebelum fondasi UI & navigasi selesai.
3. Tulis kode kecil, teruji, dan konsisten dengan struktur folder & aturan di `ARCHITECTURE.md` §3–§3.1.
4. Gunakan **data dummy/mock** untuk UI sebelum AI tersambung (mock repository). Switch via flag `USE_MOCK`.
5. Sebelum selesai: `flutter analyze` bersih, `flutter test` lulus, tidak ada secret ter-commit, disclaimer tampil.
6. Komit kecil dengan pesan jelas (Conventional Commits: `feat:`, `fix:`, `docs:`, `refactor:`, `test:`).

## 7. Definition of Done (per fitur)

- [ ] Sesuai tampilan di `docs/design/app/*` dan `DESIGN_SYSTEM.md` (bandingkan berdampingan)
- [ ] Semua state ditangani: loading, kosong, error, offline, sukses
- [ ] Disclaimer & batasan layanan tampil
- [ ] Teks UI berbahasa Indonesia awam; tidak ada string hardcode di widget (pakai `lib/l10n/app_id.arb`)
- [ ] Aksesibilitas dasar (semantics label, ukuran sentuh, kontras)
- [ ] Unit/widget test untuk logika & komponen kunci
- [ ] Tidak ada secret/PII di log atau repo
