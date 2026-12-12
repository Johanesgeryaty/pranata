# TASKS — Roadmap bertahap untuk agent

Kerjakan **berurutan per fase**. Centang saat selesai. Setiap fase berakhir dengan app yang bisa dijalankan.
Jika menemukan ambiguitas → tanyakan langsung ke pemilik proyek (keputusan & asumsi: `AGENTS.md` §5).

## Fase 0 — Fondasi (±1–2 hari)
- [ ] `flutter create pranata` (org `id.ac.bsi.pranata` atau sesuai tim), min SDK Android 26
- [ ] Salin `AGENTS.md`, `CLAUDE.md`, `docs/` ke root repo; commit awal
- [ ] Struktur folder sesuai `ARCHITECTURE.md` §3 (termasuk `env/`, `tool/`, `lib/l10n/`, `test/` mencerminkan `lib/`)
- [ ] `.gitignore` aman (secret), `analysis_options.yaml` ketat, pre-commit secret scan
- [ ] Tema: `colors.dart`, `typography.dart` (font), `ThemeData` Material 3 sesuai `DESIGN_SYSTEM.md`
- [ ] `env.dart` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `USE_MOCK`) dibaca dari `--dart-define-from-file=env/dev.json`; commit `env/example.json`
- [ ] Kunci & konfigurasi: pemilik proyek mengisi `env/dev.json` & `supabase/functions/.env` mengikuti `docs/SETUP_KEYS.md` (agent **tidak** diberi kunci asli)
- [ ] Lokalisasi: `l10n.yaml` + `lib/l10n/app_id.arb` (gen-l10n)
- [ ] `.github/workflows/ci.yaml` (analyze + test)
- [ ] Aset: logo PRANATA (sudah ada: `docs/design/brand/logo-pranata.png` → salin ke `assets/images/brand/`), font CourierPrime ke `assets/fonts/`, ikon, foto pendampingan (ambil dari `docs/design/app/` bila file asli belum ada; minta file asli ke tim)
- [ ] Salin gambar acuan ke `docs/design/` (sudah ada di paket)
**Selesai jika:** app jalan, tema terpasang, `flutter analyze` bersih.

## Fase 1 — Kerangka navigasi & Beranda (UI statis)
- [ ] `go_router` + `StatefulShellRoute` 4 tab + `PranataAppBar` + `PranataBottomNav`
- [ ] Komponen: `PillBadge`, `HeroBanner`, `ServiceCard`, `ServiceRowCard`, `CompanionCard`, `CategoryChips`, `CaseCard`, `NoteCard`
- [ ] `assets/content/cases.json` (4 kasus, teks persis dari `SCREENS.md` §1) + repository + filter kategori
- [ ] Halaman Detail Kasus `/cases/:id` di `features/cases/` (minimal; desain belum ada)
- [ ] Placeholder 3 tab lain
**Selesai jika:** Beranda mirip `docs/design/app/01-beranda-full.png`; filter bekerja; navigasi antar tab menjaga state.

## Fase 1B — Onboarding, Login & Daftar (UI + auth tiruan)
- [ ] Aset: ilustrasi onboarding 2–3 & ilustrasi Login/Daftar (karya tim sendiri, tanpa atribusi; **sementara hanya tangkapan layar** → pakai potongan/placeholder, minta file asli kemudian), logo Google resmi
- [ ] Komponen: `OnboardingPage`, `PageDots`, `AuthScaffold`, `AuthTextField`, `PasswordField`, `OrDivider`, `SocialAuthButton`, `AuthLink` (lihat `DESIGN_SYSTEM.md` §6)
- [ ] `/onboarding` (3 halaman, "Lewati"/"Lanjut", flag `onboarding_done`), `/login`, `/register`, `/change-password` sesuai `SCREENS.md` §0A
- [ ] Validasi form (nama, email, kata sandi ≥ 8; ganti sandi: konfirmasi sama) + state memuat/error
- [ ] `AuthRepository` (Mock + Remote, flag `USE_MOCK`), `AuthNotifier`, `go_router` redirect guard
- [ ] Tangkapan `06`–`10` sudah sesuai keputusan (sapaan "Anda", tanpa Tanggal Lahir, hanya Google); selisih kecil di `CROSSCHECK.md` §C jangan diubah sendiri
**Selesai jika:** alur onboarding → daftar/masuk (mock) → Beranda berjalan; tanpa sesi tab utama tidak bisa dibuka; tampilan cocok `app/06`–`10`.

## Fase 2 — Buat Surat (tanpa AI dulu)
- [ ] Template surat (4 jenis di daftar + bipartit via deep link) di `assets/legal/letter_templates`
- [ ] Layar pilih jenis (`LetterTypeCard`), `StepProgress`, form Langkah 1 (`LabeledTextField`, `RadioCard` SKTM), validasi
- [ ] Field khusus per jenis surat (tabel di `SCREENS.md` §4), `GuideCard` panduan SKTM
- [ ] `LetterPreview` realtime (font mesin tik, tanggal dinamis); autosave draf (drift)
- [ ] Langkah 2 (detail tambahan per jenis surat + kota), Langkah 3 (periksa & edit) dan Langkah 4 (unduh/cetak) — asumsi A2
- [ ] Generate PDF (`pdf`/`printing`) untuk unduh & cetak. **Jangan** buat tombol kirim WhatsApp (tidak ada di tampilan)
**Selesai jika:** pengguna bisa membuat & mengunduh/mencetak PDF surat Posbakum tanpa internet; tampilan Langkah 1 sesuai `app/04-buat-surat-full.png`.

## Fase 3 — Supabase & integrasi AI
- [ ] Buat project Supabase **Free**, aktifkan provider **Email & Google** (Anonymous sign-ins **dimatikan**); `supabase init`, migrasi `usage_counters` & `profiles` lewat `supabase migration new` (nama berawalan timestamp; ARCHITECTURE §5.4)
- [ ] Auth: Redirect URLs + deep link Android, OAuth client Google, *Confirm email* dimatikan (demo), panjang kata sandi min. 8 (ARCHITECTURE §5.5)
- [ ] `_shared/`: `auth.ts`, `quota.ts`, `gemini.ts` (structured output), `ocr.ts` (provider `gemini` dulu), `schemas.ts` (zod), `errors.ts`
- [ ] Functions: `health`, `chat`, `analyze-document`, `polish-letter`, `delete-account`; `supabase secrets set GEMINI_API_KEY GEMINI_MODEL OCR_PROVIDER`
- [ ] Kuota per user + penanganan 429 Gemini; log tanpa isi
- [ ] Prompt & skema dari `AI_PROMPTS.md` + `_shared/legal/regulations.json` awal (terverifikasi!) + `tool/sync_regulations.dart` & cek sinkron di CI (ARCHITECTURE §3.2)
- [ ] Uji batas ukuran body & waktu respons; sesuaikan batas kompres di app
- [ ] Set uji prompt (§8 AI_PROMPTS) lulus
- [ ] Keep-alive (`.github/workflows/keep-alive.yaml`) atau catatan resume sebelum demo
**Selesai jika:** pemanggilan tiap function dengan JWT pengguna login mengembalikan JSON valid; tanpa JWT (atau hanya anon key) ditolak; Google & email masuk di perangkat nyata; tidak ada secret di repo.

## Fase 4 — Tanya AI (klien)
- [ ] `PersonaHeader`, `ChatBubbleUser/Ai`, `NumberedStep`, `LetterOfferBox`, `FeedbackRow`, `FollowUpChips`, `ChatInputBar`, catatan transparansi
- [ ] Repository (Mock + Remote), `ChatNotifier`, riwayat lokal (drift)
- [ ] Render `ChatAnswer`; tombol tawaran surat → Buat Surat dengan `prefill`
- [ ] State: kosong (contoh pertanyaan), mengetik, error, offline, kuota habis, out-of-scope, confidence rendah
**Selesai jika:** alur "PHK tanpa pesangon" → langkah → tawaran Bipartit → surat terisi, sesuai `app/02-tanya-ai-full.png`.

## Fase 5 — Cek Surat (klien)
- [ ] `UploadPanel`, `BottomSheetPicker` (Galeri/Google Drive/File Saya), kamera, izin, kompres, validasi
- [ ] Panggil `analyze-document`, simpan hasil lokal, kartu "Dokumen Terakhir Diperiksa" (hasil inline)
- [ ] Hasil: `RiskIndicatorCard` (danger/caution/safe), `AccordionTile` (kewajiban, risiko + callout, rekomendasi), tombol "Tanya Asisten AI Mengenai Surat Ini"
- [ ] Consent privasi sekali jalan (sebelum unggah pertama; jujur soal Gemini free tier)
- [ ] State: izin ditolak, buram, OCR kosong, bukan dokumen hukum, timeout, kuota habis
**Selesai jika:** foto kontrak pinjol uji → hasil 🔴🟡🔵 + hal pokok + rekomendasi, sesuai `app/03-cek-surat-full.png`.

## Fase 6 — Profil, privasi, polishing
- [ ] Halaman Profil: nama & email, riwayat, **Keluar**, **hapus akun & data** (`delete-account`), ukuran teks, tentang, privasi
- [ ] Layar Ganti Kata Sandi (tanpa email; `SCREENS.md` §0A.D) — pemulihan lupa-sandi lewat email ditunda
- [ ] Enkripsi data lokal (atau ubah teks klaim sesuai `SAFETY_AND_LEGAL` §4)
- [ ] Aksesibilitas: audit semantics, kontras, skala teks 1.3×, TalkBack
- [ ] Performa & kuota: cache, batasi riwayat konteks
- [ ] Opsional: dark mode, daftar kontak LBH (`/lbh`)

## Fase 7 — Pengujian & rilis tugas
- [ ] Unit/widget/integration test; golden test 4 layar
- [ ] Uji pengguna 5–8 orang (termasuk usia 50+) → catat SUS, temuan
- [ ] **Gerbang rilis:** tinjauan praktisi hukum atas seluruh teks hukum, template surat, prompt & set uji (`SAFETY_AND_LEGAL.md` §8) — aplikasi belum boleh dipakai sebelum lulus
- [ ] Build APK rilis, ikon & splash, README, demo video
- [ ] Lengkapi Bab III laporan (Kesimpulan & Saran) berdasar hasil uji
