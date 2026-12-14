# CROSSCHECK — Keputusan & kesesuaian tampilan (putaran 5)

Dokumen ini merangkum keputusan pemilik proyek dan selisih antara **tangkapan layar** (`docs/design/app/`) dengan **teks dokumen**.
Sejak putaran 5 (rancangan diperbaiki), tangkapan `app/` sudah sesuai keputusan; dokumen mengikuti tangkapan kecuali yang dicatat di §C.

## A. Keputusan pemilik proyek

| # | Keputusan |
|---|-----------|
| K1 | **Tidak ada fitur kirim surat via WhatsApp.** |
| K2 | Subteks Buat Surat: "Cukup isi formulir singkat 4 pertanyaan, surat langsung jadi dan siap dicetak." (sesuai tangkapan putaran 5) |
| K3 | **Tidak memakai Google Cloud Vision**; OCR = Gemini multimodal. |
| K4 | **Praktisi hukum meninjau aplikasi sebelum dipakai** (gerbang: `SAFETY_AND_LEGAL.md` §8). |
| K5 | Aplikasi punya **login**: email + kata sandi dan Google (Supabase Auth). Login **wajib** (tanpa mode tamu); tombol "Lewati" onboarding → Login. |
| K6 | **Field "Tanggal Lahir" dihapus** dari Daftar (tidak dikumpulkan). |
| K7 | **Tanpa input suara/mikrofon**: kalimat mikrofon diganti "Jangan panik, ceritakan dengan tenang agar kami bisa membantu Anda!" |
| K8 | Sapaan seragam **"Anda"** (onboarding diubah dari "kamu"). |
| K9 | "Ingat Saya": tercentang = sesi tetap; tidak tercentang = keluar saat aplikasi ditutup. |
| K10 | **Ganti Kata Sandi tanpa email** (demo): email + kata sandi lama + kata sandi baru. Lupa-sandi lewat email ditunda. |
| K11 | **Verifikasi email tidak wajib** pada tahap demo. |
| K12 | Ilustrasi = karya tim sendiri, **tanpa atribusi**; saat ini hanya ada tangkapan layar (file asli menyusul). |
| K13 | Logo PRANATA resmi: `docs/design/brand/logo-pranata.png`. |
| K14 | **Login Facebook dihapus** (tampilan putaran 5): hanya email + kata sandi dan Google. |
| K15 | **Buat Surat 4 langkah** ("Langkah 1 dari 4 · 25% Selesai"); isi Langkah 2–4 masih asumsi A2. |
| K16 | Sumber utama `regulations.json` di `supabase/functions/_shared/legal/`; app memakai salinan hasil sync. |
| K17 | **Surat Bipartit menjadi kartu kelima** di daftar "Pilih Jenis Surat", setelah Surat Kuasa Dokumen Keluarga. Tangkapan `04-buat-surat-full.png` menampilkan 4 kartu, sedangkan aplikasi kini punya 5; kedua jalur (pilih kartu langsung dan tawaran Tanya AI dengan `prefill`) didukung. |
| K18 | **Surat Undangan Perundingan (Bipartit) bersifat umum** untuk mengajak pihak lain berunding (termasuk perusahaan, pemilik tanah, atau pihak berselisih). Form meminta nama pihak yang diundang (wajib), jabatan/hubungan (opsional), usulan waktu/tempat, dan pokok bahasan; tawaran AI untuk PHK mengisi awal “Pimpinan perusahaan” yang tetap bisa diedit. Prompt AI yang telah ter-deploy masih perlu ditinjau agar aturan tawarannya mencakup perselisihan yang masih bisa dirundingkan; jangan ubah fungsi/deploy sebelum ditinjau. |
| K19 | Akhir alur Buat Surat dikendalikan pengguna: setelah unduhan sukses atau cetak sukses, pengguna memilih **Selesai** atau **Buat Surat Lagi**. Kedua pilihan menghapus draf aktif dan membersihkan form/prefill; Selesai membuka Beranda. Batal atau kegagalan tidak menghapus draf dan tidak memicu reset otomatis. |
| K20 | Tanya AI dari Cek Surat membuka sesi khusus per dokumen; sesi tersebut dipakai kembali untuk dokumen yang sama dan **Percakapan baru** membuat sesi berbeda. Konteks terstruktur disimpan bersama sesi di Drift per akun dan dikirim di setiap request aktif; pengguna dapat melepas konteks. Membuka chat tidak memanggil AI. |
| K21 | Langkah 4 Buat Surat menyediakan **Unduh PDF**, **Cetak**, dan **Bagikan**. Unduh Android 10+ menulis ke MediaStore Downloads tanpa izin; Android 9 ke bawah memakai SAF supaya tidak meminta izin dan pengguna dapat memilih Downloads. Nama file memuat jenis surat dan waktu, dibuat unik, serta tidak menimpa file. Berhasil menyimpan menampilkan konfirmasi lokasi dan kartu sukses; gagal/batal mempertahankan draf. Bagikan hanya membuka share sheet. |

## B. Tangkapan layar yang berbeda dari keputusan

Semua selisih putaran sebelumnya **sudah diperbaiki di rancangan** (putaran 5): subteks Buat Surat tanpa WhatsApp, kalimat mikrofon diganti, onboarding memakai "Anda", Tanggal Lahir dihapus, dan tombol Facebook dihapus.

| Tangkapan | Catatan | Yang berlaku |
|---|---|---|
| `07-onboarding-2.png` | Tertulis "anda" (huruf kecil) | "Anda" (EYD, K8) |
| `04-buat-surat-full.png` | Tangkapan menampilkan 4 kartu dan label Bipartit lama; aplikasi kini menampilkan 5 kartu dengan judul “Surat Undangan Perundingan (Bipartit)” sebagai kartu terakhir (K17–K18) | Daftar aplikasi memakai teks dan form umum K18; tangkapan tetap menjadi acuan visual empat kartu lainnya |
| *(tidak ada)* | Layar Ganti Kata Sandi & Langkah 2–4 Buat Surat belum punya tangkapan | Dirancang minimal (`SCREENS.md` §0A.D, §4) |

## C. Kesesuaian layar (hasil cek)

Beranda, Tanya AI, Cek Surat, Buat Surat, bottom sheet, onboarding 1–3, Login, dan Daftar sudah dituangkan ke `SCREENS.md` (Cek Surat: kartu biru memakai ikon centang di kanan, bukan chevron; kanvas tangkapan Cek Surat 490 px tetapi isi layarnya ±390 px seperti layar lain — sisanya transparan).
Selisih visual kecil yang **dibiarkan**: field Nama tanpa ikon kiri; label Login abu gelap vs label Daftar biru tua; latar auth/onboarding putih polos vs latar app `#FAF8FF`; tulisan "hukum - hukum" di onboarding 3.

## C2. Penyesuaian putaran 4 (dokumen dicocokkan ulang dengan tangkapan `app/`)

Tangkapan layar yang dipakai identik dengan isi `docs/design/app/` (dicek per file). Yang diubah di dokumen:

| Dokumen | Perubahan |
|---|---|
| `DESIGN_SYSTEM.md` §2 | Warna diambil ulang dari piksel: `textPrimary #131B2E`, `textSecondary #424750`, `userBubble #7CC9FD`, gradasi hero `#02477D → #026491`, `dangerContainer #FFDAD6`, `cautionContainer #FFE082`, `safeContainer #E2E7FF`; token baru `iconBlueSoft`, `cautionSoft`, `authField`, `authBackground`; pemakaian `surfaceTint` vs `surfaceTint2` diperjelas |
| `DESIGN_SYSTEM.md` §6 | Rincian komponen: chip dasar hukum lavender (bukan abu), CompanionCard/NoteCard/AccordionTile/RadioCard/GuideCard/LetterTypeCard/FeedbackRow/SocialAuthButton/BottomSheetPicker disesuaikan dengan tampilan |
| `SCREENS.md` | Lebar layar; warna chip & kartu Beranda; ikon "Pertanyaan Anda" (ikon orang, bukan ⓘ); gaya label & chip pertanyaan lanjutan; detail kartu hasil Cek Surat & accordion "Rekomendasi" (ikon "!" menggantikan nomor); ikon tiap jenis surat; detail kartu langkah, radio SKTM, panduan SKTM, pratinjau; detail Login/Daftar (warna field, label, logo sosial); rujukan keputusan "Lewati" diperbaiki ke K5 |
| `SCREENS.md`, `AGENTS.md` §4.2, `SAFETY_AND_LEGAL.md` §2 | Disclaimer Beranda = teks di kotak kartu catatan (sesuai tampilan); disclaimer panjang dipindah ke halaman Tentang; teks Catatan Transparansi disamakan dengan tampilan; disclaimer pada jawaban AI, hasil Cek Surat, dan pratinjau surat ditandai sebagai **tambahan wajib yang tidak terlihat di tangkapan** |
| `SCREENS.md` §4 | Dicatat: subteks menyebut "3 pertanyaan" sedangkan formulir Langkah 1 memuat 4 pertanyaan bernomor (teks disalin persis) — *selesai di putaran 5: rancangan kini menyebut "4 pertanyaan"* |

## C3. Penyesuaian putaran 5 (rancangan diperbaiki)

Tangkapan `app/01`–`10` diganti dengan versi baru. Perubahan visual yang ditemukan (selain itu identik; header & bottom nav hanya berbeda bayangan halus):

| Layar | Perubahan di rancangan | Dokumen yang disesuaikan |
|---|---|---|
| Onboarding 1–2 | "Kamu/kamu" → "Anda/anda" | `SCREENS.md` §0A.A |
| Login, Daftar | Tombol Facebook dihapus; tinggal Google | Semua dokumen (AGENTS, README, PRD, ARCHITECTURE, SAFETY, TASKS, SCREENS, DESIGN_SYSTEM) |
| Daftar | Field Tanggal Lahir dihapus (tinggi 1158 → 1016 px) | `SCREENS.md` §0A.C |
| Buat Surat | Subteks "…4 pertanyaan…siap dicetak."; "Langkah 1 dari 4 · 25% Selesai"; kalimat bantuan baru | `SCREENS.md` §4, `AGENTS.md` A2, `PRD.md` F4, `TASKS.md` Fase 2, `DESIGN_SYSTEM.md` |

## C4. Perapian struktur folder (putaran 5b)

| Dokumen | Perubahan |
|---|---|
| `ARCHITECTURE.md` §3, §3.1, §3.2 | Pohon folder lengkap (config, `env/`, `.github/workflows/`, `tool/`, subfolder aset, `lib/l10n/`, `core/database`, `core/legal`, `core/errors`, fitur `cases`, isi standar tiap fitur, `test/` mencerminkan `lib/`, `supabase/functions/tests/`); aturan ketergantungan antarlapisan |
| `ARCHITECTURE.md`, `AGENTS.md`, `AI_PROMPTS.md`, `SAFETY_AND_LEGAL.md`, `TASKS.md`, `README.md` | **`regulations.json` dipindah**: sumber utama `supabase/functions/_shared/legal/regulations.json` (bisa dibaca Edge Function); app memakai salinan hasil `tool/sync_regulations.dart`, dicek di CI (keputusan K16) |
| `ARCHITECTURE.md` §5.4, §8, `TASKS.md` | Migrasi Supabase memakai awalan timestamp (`supabase migration new`); konfigurasi lewat `--dart-define-from-file=env/dev.json` |
| `ARCHITECTURE.md` §7 | `LetterDraft.step(1..4)`; `Regulation` + `reviewer`, `status` |

## C5. Panduan kunci (putaran 5c)

Ditambahkan `docs/SETUP_KEYS.md` (lembar isian, langkah Supabase/Gemini/Google OAuth, `.gitignore`, uji cepat, troubleshooting) serta templat `env/example.json` dan `supabase/functions/.env.example`; README, AGENTS, ARCHITECTURE, dan TASKS menautkannya.

## D. Butir yang masih terbuka

- **O1 — Persetujuan saat daftar.** Jawaban "6. c." tidak cocok dengan pertanyaannya (hanya ada pilihan ya/tidak), jadi **belum dianggap diputuskan**. Sementara mengikuti tampilan (tanpa kotak persetujuan) dan dijadikan butir tinjauan praktisi. Konfirmasi bila ingin lain.
- **O2 — Laporan tugas** perlu diselaraskan: OCR memakai Gemini (bukan Cloud Vision).
- **O3 — Aset:** file asli ilustrasi (sementara dari tangkapan layar) dan logo Google resmi.
- **O4 — Pemulihan kata sandi bagi yang lupa:** belum didukung selama demo; direncanakan lewat email setelah SMTP siap.
- **O5 — Teks layar Ganti Kata Sandi** (judul, label, tombol) adalah usulan; belum ada desain visual.
