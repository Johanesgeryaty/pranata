# TASKS — Roadmap bertahap untuk agent

Kerjakan **berurutan per fase**. Centang saat selesai. Setiap fase berakhir dengan app yang bisa dijalankan.
Jika menemukan ambiguitas → tanyakan langsung ke pemilik proyek (keputusan & asumsi: `AGENTS.md` §5).

## Fase 0 — Fondasi (±1–2 hari)
- [x] Fondasi Flutter `pranata`; applicationId `id.ac.bsi.pranata`, min SDK Android 26
- [x] `AGENTS.md`, `CLAUDE.md`, dan `docs/` tersedia di root repo; repo sudah memiliki commit awal
- [x] Struktur folder mengikuti `ARCHITECTURE.md` §3, termasuk `env/`, `tool/`, `lib/l10n/`, dan `test/` yang mencerminkan `lib/`
- [x] `.gitignore` melindungi konfigurasi/secret lokal; `analysis_options.yaml` ketat; pre-commit secret scan aktif melalui `.githooks`
- [x] Tema Material 3: `colors.dart`, `typography.dart`, dan `ThemeData` mengikuti `DESIGN_SYSTEM.md`
- [x] `env.dart` membaca `SUPABASE_URL`, `SUPABASE_ANON_KEY`, dan `USE_MOCK`; `env/example.json` memakai `USE_MOCK: true`
- [x] Lokalisasi: `l10n.yaml` + `lib/l10n/app_id.arb` dan kelas `gen-l10n`
- [x] `.github/workflows/ci.yaml` menjalankan analyze dan test
- [x] Aset logo, font Plus Jakarta Sans/Courier Prime, ikon Material, dan foto pendampingan sementara hasil potongan `docs/design/app/01-beranda-full.png` tersedia
- [x] Gambar acuan sudah tersedia di `docs/design/`
- [ ] Pemilik proyek mengisi `env/dev.json` dan `supabase/functions/.env` saat backend dipakai; file tersebut sengaja tidak dibuat atau diisi pada mode mock
**Selesai jika:** app jalan, tema terpasang, `flutter analyze` bersih.

## Fase 1 — Kerangka navigasi & Beranda (UI statis)
- [x] `go_router` + `StatefulShellRoute` 4 tab + `PranataAppBar` + `PranataBottomNav`
- [x] Komponen: `PillBadge`, `HeroBanner`, `ServiceCard`, `ServiceRowCard`, `CompanionCard`, `CategoryChips`, `CaseCard`, `NoteCard`
- [x] `assets/content/cases.json` (4 kasus, teks persis dari `SCREENS.md` §1) + repository + filter kategori
- [x] Halaman Detail Kasus `/cases/:id` di `features/cases/` (minimal; desain belum ada)
- [x] Placeholder 3 tab lain
**Selesai jika:** Beranda mirip `docs/design/app/01-beranda-full.png`; filter bekerja; navigasi antar tab menjaga state.

## Fase 1B — Onboarding, Login & Daftar (UI + auth tiruan)
- [x] Aset: ilustrasi onboarding 2-3 dan Login/Daftar dari potongan tangkapan layar; logo G Google dipotong dari tangkapan yang tersedia (file ilustrasi asli diminta kemudian)
- [x] Komponen: OnboardingPage, PageDots, AuthScaffold, AuthTextField, PasswordField, OrDivider, SocialAuthButton, AuthLink
- [x] /onboarding tiga halaman dengan onboarding_done, /login, /register, dan /change-password sesuai SCREENS.md 0A
- [x] Validasi form nama, email, kata sandi minimal 8 karakter, konfirmasi kata sandi, serta state memuat dan error
- [x] MockAuthRepository, AuthNotifier, dan go_router redirect guard; integrasi auth remote di Fase 3
- [x] Alur layar mengikuti keputusan tangkapan 06-10: sapaan Anda, tanpa Tanggal Lahir, hanya Google
**Selesai jika:** alur onboarding → daftar/masuk (mock) → Beranda berjalan; tanpa sesi tab utama tidak bisa dibuka; tampilan cocok `app/06`–`10`.

## Fase 2 — Buat Surat (tanpa AI dulu)
- [x] Template lima jenis surat (Bipartit tersedia sebagai kartu kelima dan tetap mendukung prefill dari Tanya AI) di assets/legal/letter_templates; semua status draft, tanpa rujukan hukum yang belum diverifikasi
- [x] Layar pilih jenis, StepProgress, form Langkah 1 (LabeledTextField, SKTM RadioCard), dan validasi
- [x] Field khusus tiap jenis surat dan panduan SKTM dengan catatan persyaratan lokal dapat berbeda
- [x] Pratinjau realtime memakai Courier Prime, tanggal dinamis, dan autosave draf lokal dengan Drift
- [x] Langkah 2 (detail tambahan dan kota), Langkah 3 (periksa/edit), serta Langkah 4 (unduh/cetak)
- [x] PDF A4 memakai Courier Prime untuk simpan/cetak; tanpa tombol WhatsApp
- [x] Langkah 4 mempertahankan Unduh PDF dan Cetak; sukses memberi pilihan eksplisit Selesai atau Buat Surat Lagi, reset hanya atas pilihan pengguna, dan draf batal/gagal tetap tersimpan
- [x] Unduh PDF menyimpan ke Downloads tanpa izin (MediaStore Android 10+, SAF Android 9 ke bawah), nama unik; Cetak dan Bagikan terpisah; gagal/batal mempertahankan draf
**Selesai jika:** pengguna bisa membuat & mengunduh/mencetak PDF surat Posbakum tanpa internet; tampilan Langkah 1 sesuai `app/04-buat-surat-full.png`.

## Fase 3 — Supabase & integrasi AI
- [x] Migrasi lokal bertimestamp `usage_counters` & `profiles` lewat `supabase migration new`, RLS sesuai ARCHITECTURE §5.4
- [ ] Pengaturan cloud Supabase Free: provider Email & Google aktif, Anonymous sign-ins mati, Redirect URLs, *Confirm email* mati (demo), dan panjang kata sandi min. 8 (ARCHITECTURE §5.5)
- [x] App menjalankan email/Google Auth Supabase saat `USE_MOCK=false`; mock tetap aktif saat `USE_MOCK=true`; Ganti Kata Sandi dan Keluar tersambung
- [x] Deep link Android `id.ac.bsi.pranata://login-callback`; error auth dipetakan ke pesan Bahasa Indonesia
- [ ] OAuth client Google Android/Web disiapkan di Google Cloud dan Supabase
- [x] `_shared/`: `auth.ts`, `quota.ts`, `gemini.ts` (structured output), `ocr.ts` (provider `gemini` dulu), `schemas.ts` (zod), `errors.ts`, `cors.ts`, dan `prompts/*.ts`
- [x] Functions: `health`, `chat`, `analyze-document`, `polish-letter`, `delete-account` (secret dan deploy dijalankan pemilik proyek)
- [x] Kuota per user + kuota global opsional dan penanganan 429 Gemini; log tanpa isi
- [x] Prompt & skema dari `AI_PROMPTS.md` + `_shared/legal/regulations.json` awal berstatus draft + `tool/sync_regulations.dart` & cek sinkron di CI (ARCHITECTURE §3.2)
- [x] Batas ukuran body & timeout function; tes fungsi kuota dan autentikasi
- [ ] Set uji prompt (§8 AI_PROMPTS) lulus
- [ ] Keep-alive (`.github/workflows/keep-alive.yaml`) atau catatan resume sebelum demo
**Selesai jika:** pemanggilan tiap function dengan JWT pengguna login mengembalikan JSON valid; tanpa JWT (atau hanya anon key) ditolak; Google & email masuk di perangkat nyata; tidak ada secret di repo.

## Fase 4 — Tanya AI (klien)
- [x] `PersonaHeader`, `ChatBubbleUser/Ai`, `NumberedStep`, `LetterOfferBox`, `FeedbackRow`, `FollowUpChips`, `ChatInputBar`, catatan transparansi
- [x] Repository (Mock + Remote), `ChatNotifier`, riwayat lokal (drift) terpisah per akun
- [x] Render `ChatAnswer`; tombol tawaran surat → Buat Surat dengan `prefill`
- [x] State: kosong (contoh pertanyaan), mengetik, error, offline, kuota habis, out-of-scope, confidence rendah
**Selesai jika:** alur "PHK tanpa pesangon" → langkah → tawaran Bipartit → surat terisi, sesuai `app/02-tanya-ai-full.png`.

## Fase 5 — Cek Surat (klien)
- [x] `UploadPanel`, `BottomSheetPicker` (Galeri/Google Drive/File Saya), kamera, izin, kompres, validasi
- [x] Panggil `analyze-document`, simpan hasil lokal, kartu "Dokumen Terakhir Diperiksa" (hasil inline)
- [x] Hasil: `RiskIndicatorCard` (danger/caution/safe), `AccordionTile` (kewajiban, risiko + callout, rekomendasi), tombol "Tanya Asisten AI Mengenai Surat Ini"
- [x] Consent privasi sekali jalan (sebelum unggah pertama; jujur soal Gemini free tier)
- [x] State: izin ditolak, buram, OCR kosong, bukan dokumen hukum, timeout, kuota habis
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
