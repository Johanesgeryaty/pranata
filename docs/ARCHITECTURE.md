# ARCHITECTURE — Pranata

**Keputusan:** Flutter (Dart) · backend **Supabase Free plan** (Edge Functions + Postgres + **Auth: email & Google**) · Gemini API (termasuk OCR; tanpa Cloud Vision).
Alasan memilih Supabase dibanding Firebase ada di §10.

## 1. Prinsip

1. **Secret tidak pernah di app.** Mobile → Supabase Edge Function → Gemini (± OCR). `GEMINI_API_KEY` hanya sebagai *Supabase secret*.
   (Kunci `anon` Supabase di app memang publik — itu normal; keamanan data diatur RLS + verifikasi JWT di function.)
2. **Semua dalam batas free plan** (lihat §9): hemat panggilan, kompres gambar, kuota per pengguna, tanpa layanan berbayar wajib.
3. **Feature-first + layered** (presentation / domain / data); repository punya implementasi `Mock` dan `Remote` (`USE_MOCK`).
4. **Data pengguna lokal dulu**; server stateless (tidak menyimpan isi chat/dokumen).
5. **Konten hukum = data**, bukan hardcode: regulasi di `supabase/functions/_shared/legal/regulations.json` (sumber utama, disalin ke app — §3.2); kontak, template surat, dan kasus di `assets/legal` & `assets/content`.

## 2. Diagram

```
┌──────────────┐ supabase.functions.invoke ┌─────────────────────────────┐
│ Flutter App  │ ───────────────────────►  │ Supabase Edge Functions     │──► Gemini API (chat, analisis, PDF, gambar)
│ (Android)    │ ◄───────────────────────  │  chat | analyze-document |  │
└──────┬───────┘   JWT (pengguna login)    │  polish-letter | health     │
       │                                   │  verifikasi JWT + kuota     │
       │ drift (SQLite lokal)              └──────────────┬──────────────┘
       ▼                                                  ▼
 riwayat chat / dokumen / surat / draf        Postgres: usage_counters (kuota harian)
```

**Cek Surat:** pilih/foto → validasi & kompres → base64 → `analyze-document` → Gemini multimodal (OCR + analisis, JSON schema) → respons → simpan lokal → kartu hasil inline.
**Tanya AI:** `chat` {messages[-12:], docContext?} → Gemini (system prompt + schema `ChatAnswer`) → render komponen.
**Buat Surat:** template lokal + form → (opsional) `polish-letter` → pratinjau → PDF lokal.

## 3. Struktur repo

```
pranata/
├── AGENTS.md  CLAUDE.md  README.md
├── docs/                                  ← dokumen proyek + design/ (acuan visual)
├── pubspec.yaml  analysis_options.yaml  l10n.yaml
├── .gitignore  .gitleaks.toml
├── env/
│   ├── example.json                       ← templat kunci app (di-commit, nilai placeholder)
│   └── dev.json                           ← nilai asli (DI-GITIGNORE)
├── .github/workflows/
│   ├── ci.yaml                            ← analyze, test, build APK debug, deno lint/test, secret scan, cek sinkron regulasi
│   └── keep-alive.yaml                    ← cron memanggil `health` (§9)
├── tool/
│   └── sync_regulations.dart              ← salin regulations.json dari supabase/ ke assets/ (lihat §3.2)
├── assets/
│   ├── images/
│   │   ├── brand/       (logo-pranata.png)
│   │   ├── onboarding/  (ilustrasi halaman 2–3)
│   │   ├── auth/        (ilustrasi Login/Daftar)
│   │   ├── social/      (logo Google resmi)
│   │   └── home/        (foto pendampingan)
│   ├── fonts/           (Plus Jakarta Sans bila dibundel; CourierPrime-*.ttf untuk pratinjau & PDF)
│   ├── content/cases.json
│   └── legal/
│       ├── regulations.json               ← SALINAN hasil sync — jangan diedit manual
│       ├── contacts.json
│       └── letter_templates/*.json
├── lib/
│   ├── main.dart                          ← bootstrap (Supabase.initialize, ProviderScope)
│   ├── app.dart                           ← MaterialApp.router + tema + lokalisasi
│   ├── l10n/app_id.arb                    ← semua teks UI (gen-l10n)
│   ├── core/
│   │   ├── config/env.dart                ← baca --dart-define-from-file
│   │   ├── theme/                         ← colors.dart, typography.dart, app_theme.dart (ThemeExtension)
│   │   ├── router/                        ← app_router.dart, routes.dart, auth_guard.dart
│   │   ├── widgets/                       ← komponen reusable DESIGN_SYSTEM §6
│   │   ├── database/                      ← drift: app_database.dart, tables/, daos/
│   │   ├── supabase/                      ← client & pemanggil Edge Function
│   │   ├── legal/                         ← pemuat bersama regulations.json & contacts.json (model + repository)
│   │   ├── errors/                        ← AppFailure + pemetaan pesan (§8)
│   │   └── utils/                         ← validator, formatter tanggal, kompres gambar
│   └── features/
│       ├── onboarding/
│       ├── auth/                          ← login, daftar, ganti kata sandi
│       ├── home/                          ← Beranda + filter kasus
│       ├── cases/                         ← detail kasus /cases/:id
│       ├── chat/                          ← Tanya AI
│       ├── scan/                          ← Cek Surat
│       ├── letters/                       ← Buat Surat (4 langkah) + PDF
│       └── profile/
│           (setiap fitur memakai pola yang sama:)
│           ├── presentation/ {screens/, widgets/, controllers/}
│           ├── domain/       {models/, repositories/}        ← model freezed + antarmuka repository (abstract)
│           └── data/         {repositories/, datasources/, dto/}  ← *_repository_mock.dart & *_repository_remote.dart
├── test/                                  ← mencerminkan struktur lib/
│   ├── core/ ...
│   ├── features/<fitur>/ ...
│   ├── goldens/                           ← file golden 4 layar utama
│   └── fixtures/                          ← contoh JSON respons AI
├── integration_test/
└── supabase/
    ├── config.toml
    ├── migrations/
    │   ├── 20261210000001_usage_counters.sql
    │   └── 20261210000002_profiles.sql
    └── functions/
        ├── _shared/
        │   ├── cors.ts  auth.ts  quota.ts  gemini.ts  ocr.ts  schemas.ts  errors.ts
        │   ├── prompts/*.ts
        │   └── legal/
        │       ├── regulations.json       ← SUMBER UTAMA data regulasi (satu-satunya yang diedit)
        │       └── regulations.ts         ← import JSON + pilih potongan per kategori
        ├── .env.example                   ← templat secret (salin → .env, di-gitignore)
        ├── chat/index.ts
        ├── analyze-document/index.ts
        ├── polish-letter/index.ts
        ├── delete-account/index.ts
        ├── health/index.ts
        └── tests/                         ← deno test per function (+ fixtures)
```

### 3.1 Aturan struktur
- **Satu arah ketergantungan:** `presentation → domain ← data`. `presentation` tidak memanggil Supabase/drift langsung; hanya lewat repository (provider Riverpod).
- `features/*` tidak saling meng-import isi internal fitur lain; yang dipakai bersama dipindah ke `core/`. Navigasi antarfitur lewat rute (`go_router`), mis. Tanya AI → `/letters?type=…`.
- Nama file `snake_case.dart`; satu widget publik per file; file hasil generator (`*.g.dart`, `*.freezed.dart`) tidak diedit manual.
- Semua teks UI dari `lib/l10n/app_id.arb` (gen-l10n, `l10n.yaml`); tidak ada string hardcode di widget.

### 3.2 Data regulasi: satu sumber utama
- **Sumber utama:** `supabase/functions/_shared/legal/regulations.json`. Hanya file ini yang diedit (dan ditinjau praktisi — `SAFETY_AND_LEGAL.md` §8).
- Edge Function memuatnya dengan import statis (`import data from "./regulations.json" with { type: "json" };`) agar ikut ter-bundle saat deploy; `regulations.ts` memilih potongan sesuai kategori untuk `regulation_context` (`AI_PROMPTS.md`).
- App memakai **salinan** `assets/legal/regulations.json` (untuk tampilan offline, dasar hukum di surat & kartu kasus). Salinan dibuat dengan `dart run tool/sync_regulations.dart`; CI gagal bila kedua file berbeda.
- Format tiap entri: `{ id, name, short, topic, verified_at, source_url, reviewer, status }` (lihat §7 `Regulation`).

## 4. Paket Flutter

`supabase_flutter`, `flutter_riverpod`, `go_router`, `freezed` + `json_serializable`, `drift` + `sqlite3_flutter_libs`,
`shared_preferences` (flag onboarding/"Ingat Saya"), `image_picker`, `file_picker`, `flutter_image_compress`, `permission_handler`,
`flutter_localizations` (gen-l10n), `pdf`, `printing`, `url_launcher` (tautan kontak LBH; bukan untuk kirim surat), `google_fonts`, `flutter_markdown`, `flutter_secure_storage`, `intl`,
`mocktail`. *(Opsional OCR on-device: `google_mlkit_text_recognition`.)*

## 5. Supabase

### 5.1 Setup
- Buat project **Free**, region terdekat (mis. Singapore). Aktifkan **Authentication → Providers**: Email, Google (Facebook **tidak** dipakai — K14). **Matikan Anonymous sign-ins.** Detail auth di §5.5.
- App: `Supabase.initialize(url, anonKey)`; sesi disimpan otomatis oleh SDK; router mengikuti `onAuthStateChange`.
- Secrets: isi `supabase/functions/.env` (dari `.env.example`) lalu `supabase secrets set --env-file supabase/functions/.env` (jangan commit). Panduan lengkap: `SETUP_KEYS.md`.
- Deploy: `supabase functions deploy chat analyze-document polish-letter health`.

### 5.2 Edge Functions (Deno/TypeScript)

| Function | Input (JSON) | Output |
|---|---|---|
| `chat` | `{messages:[{role,text}], docContext?:{title,category,findings:[{title,explanation,regulationId?}]}}` | `ChatAnswer` (AI_PROMPTS §3) |

`docContext` divalidasi dengan batas panjang per field dan jumlah temuan. Isinya ringkasan analisis saja, tidak pernah teks/foto dokumen atau nama, nomor telepon, dan alamat pengguna. App mengirimnya pada setiap request selama konteks percakapan aktif; Edge Function menyisipkannya ke masukan sebagai data dokumen tidak tepercaya, bukan instruksi. Sesi dan konteks dokumen disimpan bersama di Drift lokal per akun. Sesi awal dipilih berdasarkan ID dokumen; **Percakapan baru** membuat sesi baru untuk dokumen yang sama.
| `analyze-document` | `{fileBase64, mimeType: image/jpeg|image/png|application/pdf, hint?}` | `DocumentAnalysis` (AI_PROMPTS §4) |
| `polish-letter` | `{letterType, facts, rawStory}` | `{polishedStory, economicStatusSuggestion?, missingInfo[]}` |
| `delete-account` | — (identitas dari JWT) | `{ok:true}` — menghapus pengguna via `auth.admin.deleteUser` (service role, hanya di function) |
| `health` | — | `{ok:true}` (dipakai keep-alive, lihat §9) |

Semua function: `verify_jwt = true` (default) → hanya pengguna **login** (bukan anon key saja); baca `user.id` dari JWT.

### 5.3 Wajib di setiap function
1. CORS hanya bila perlu (app native tidak butuh); validasi body (zod) — tolak tipe/ukuran salah (400/413).
2. **Kuota harian per user** via tabel `usage_counters` (service role). Default: chat 40/hari, dokumen 6/hari, polish 15/hari (atur lewat env). Habis → error `QUOTA_USER`.
3. Tangani 429/kuota dari Gemini → error `QUOTA_GLOBAL` + pesan ramah; retry 1× dengan backoff; timeout < 60 dtk.
4. **Tanpa menyimpan/ men-log isi** chat/dokumen (`console.log` hanya metadata).
5. Nama model dari env `GEMINI_MODEL` (jangan hardcode; nama model berubah — cek dokumen Gemini API terbaru).
6. Structured output (`responseMimeType: application/json` + `responseSchema`) lalu validasi ulang di server.
7. Hemat CPU: batas **2 dtk CPU/permintaan** (I/O asinkron tidak dihitung) — jangan lakukan parsing/manipulasi gambar berat di function; kompres di app.

### 5.4 Skema DB (migrasi `…_usage_counters.sql`)

```sql
create table public.usage_counters (
  user_id uuid not null,
  day date not null default current_date,
  chat_count int not null default 0,
  doc_count int not null default 0,
  polish_count int not null default 0,
  primary key (user_id, day)
);
alter table public.usage_counters enable row level security;  -- tanpa policy: hanya service role (function) yang mengakses
```

Migrasi `…_profiles.sql` — profil (data akun minimal; **tanpa** isi chat/dokumen):

```sql
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
create policy "profil sendiri: baca"  on public.profiles for select using (auth.uid() = id);
create policy "profil sendiri: ubah"  on public.profiles for update using (auth.uid() = id);
-- baris dibuat oleh trigger `handle_new_user()` (security definer) dari raw_user_meta_data {full_name}
```

Opsional (metrik uji pengguna, tanpa isi percakapan): `message_feedback(id, rating smallint, category text, created_at)` — insert via function, RLS tertutup.

### 5.5 Autentikasi (Supabase Auth)
- **Metode:** email + kata sandi (jalur utama) dan Google — sesuai layar Login/Daftar (tanpa Facebook).
- **Sosial (OAuth):** pakai `signInWithOAuth` (browser/Custom Tab) lalu kembali lewat **deep link** (daftarkan skema URL di `AndroidManifest` dan *Redirect URLs* Supabase). Alternatif Google native (`google_sign_in` + `signInWithIdToken`) hanya bila perlu pengalaman lebih mulus.
  Prasyarat di luar kode: **Google Cloud OAuth client** (Android + Web; Client ID/Secret ke Supabase) — **verifikasi syarat terbaru** (mis. layar persetujuan OAuth & URL kebijakan privasi).
- **Kata sandi:** hanya Supabase Auth yang menangani/menyimpan (hash). App tidak pernah menyimpan atau me-log kata sandi. Set panjang minimum 8 di pengaturan Auth.
- **Verifikasi email: DIMATIKAN untuk demo** (Authentication → Providers → Email → matikan *Confirm email*), sehingga tidak butuh pengiriman email. Bila nanti diaktifkan atau pemulihan lewat email dibuat: pakai **SMTP kustom** (layanan email bawaan Supabase setahu saya sangat dibatasi lajunya — **cek dokumentasi terbaru**).
- **Ganti kata sandi (tanpa email):** `signInWithPassword(email, lama)` → `updateUser(password: baru)` → `signOut` (SCREENS §0A.D). Jangan membuat reset "email + sandi baru" tanpa bukti kepemilikan. Pemulihan lupa-sandi (`resetPasswordForEmail`) **ditunda**.
- **"Ingat Saya":** SDK menyimpan sesi secara default. Tercentang = pertahankan; tidak tercentang = `signOut` saat aplikasi ditutup (keputusan K9).
- **Router:** `go_router` `redirect` + `refreshListenable` dari stream auth: belum login → `/onboarding` (bila belum selesai) atau `/login`; sudah login → `/home`. Flag onboarding di `shared_preferences`.
- **Keluar:** `signOut`. **Hapus akun:** panggil function `delete-account`, lalu hapus data lokal akun itu.
- **Data lokal:** database drift diberi kolom/partisi `user_id` agar riwayat tidak tercampur antar akun pada satu perangkat.

## 6. OCR (pluggable, `OCR_PROVIDER`)

| Provider | Kapan | Catatan free plan |
|---|---|---|
| `gemini` **(default)** | Gambar dikirim langsung ke Gemini (multimodal) dalam satu panggilan bersama prompt analisis | Tanpa layanan tambahan; PDF juga lewat jalur ini |
| `mlkit` | OCR di perangkat (`google_mlkit_text_recognition`), kirim teks saja ke Gemini | Gratis, offline, lebih privat; akurasi bergantung kualitas foto |

Antarmuka: `OcrProvider { Future<OcrResult> extract(bytes, mime) }` (tetap pluggable agar mudah diganti, tetapi hanya `gemini` yang wajib diimplementasikan).
**Keputusan pemilik proyek: tidak memakai Google Cloud Vision.** Jika laporan masih menyebut Cloud Vision, selaraskan laporan: OCR dilakukan oleh Gemini multimodal.

## 7. Model data (domain)

```dart
ChatSession { id, title, category, documentId?, documentContextJson?, createdAt, updatedAt }
ChatMessage { id, sessionId, role(user|ai), text, structured(ChatAnswer?), createdAt, feedback(up|down|null) }
ChatAnswer  { outOfScope, category, sessionTitle, empathy, clarifyingQuestions[], steps[{title, body, legalBasis?}],
              letterOffer?{type,label,prefill}, followUps[], sources[], confidence, referral?, disclaimer }

ScannedDocument { id, createdAt, sourceType(image|pdf), localPath?, category, title, analysis(DocumentAnalysis), status }
DocumentAnalysis { documentType, category, title, indicatorSummary{danger,warning,safe}, findings[Finding],
                   keyPoints[{title, body, callout?}] /* tepat 2: kewajiban, risiko */, recommendations[], unreadableParts[],
                   confidence, needsLawyer, disclaimer }
Finding { level(danger|warning|safe), title, clauseQuote, explanation, legalBasis?, recommendation? }

UserProfile { id, fullName, email, provider(email|google), createdAt }
LetterDraft { id, type, fields{}, step(1..4), updatedAt }
GeneratedLetter { id, draftId, type, renderedText, pdfPath?, createdAt }

LegalCase { id, category, categoryLabel, iconKey, tone, legalChip, title, summary, detail }
Regulation { id, name, short, topic, verified_at, source_url, reviewer, status(draft|reviewed|rejected) }
```

## 8. Konfigurasi & lingkungan

- Nilai lingkungan di `env/dev.json` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `USE_MOCK`), dijalankan dengan `flutter run --dart-define-from-file=env/dev.json`. `env/example.json` di-commit sebagai contoh; `env/dev.json` di-gitignore.
- Migrasi dibuat dengan `supabase migration new <nama>` (awalan timestamp otomatis) — jangan memberi nomor manual.
- Secret function hanya via `supabase secrets`. `.gitignore`: `.env*`, `env/*.json` kecuali `env/example.json`, `supabase/.env`, `*.jks`, `key.properties`, service-account JSON.
- Pre-commit secret scan (mis. gitleaks).
- Error standar → `AppFailure`: `Network, Timeout, Server, QuotaUser, QuotaGlobal, Unreadable, OutOfScope, BadOutput, Unknown`; satu pemetaan ke pesan Indonesia ramah.

## 9. Catatan Free plan (WAJIB dipahami agent & tim)

*(Angka diverifikasi dari dokumentasi resmi per Desember 2026; cek ulang sebelum demo.)*

| Hal | Fakta | Dampak/aksi |
|---|---|---|
| Supabase pause | Proyek Free **dipause setelah ±7 hari aktivitas rendah**; bisa di-resume dari dashboard (data aman hingga 1 tahun) | Sebelum demo/penilaian: buka dashboard & resume. Opsi: GitHub Actions cron memanggil query/`health` tiap beberapa hari (pastikan juga menyentuh database agar dihitung aktif) |
| Edge Function | 256 MB memori, 150 dtk wall-clock (Free), **2 dtk CPU**, 100 fungsi/proyek | Cukup untuk proksi Gemini; hindari kerja CPU berat |
| Ukuran request | Batas body belum terkonfirmasi di dokumentasi yang saya baca | Kompres gambar ke ≤ ~1 MB, PDF ≤ ~4 MB di app; **uji** dan sesuaikan; jika perlu pakai Supabase Storage sementara (hapus setelah diproses) |
| Gemini API | Ada **free tier** dengan batas RPM/RPD per proyek/kunci (nilai & nama model berubah — lihat AI Studio) | Satu kunci dipakai semua pengguna → pakai kuota per user (§5.3) + pesan "layanan sedang ramai". Free tier umumnya mengizinkan Google memakai data untuk meningkatkan produk → **cek syarat resmi** dan ungkapkan ke pengguna (SAFETY_AND_LEGAL §4) |
| Supabase Auth | Batas pengguna aktif bulanan (& laju email bila nanti dipakai) pada Free plan | Cek angka resmi terbaru; SMTP kustom hanya perlu bila verifikasi/reset email diaktifkan nanti; uji alur Google di perangkat nyata |
| Firebase (alternatif) | Cloud Functions **tidak bisa dipakai di Spark**; butuh Blaze (billing account + metode pembayaran) | Tidak dipilih — lihat §10 |

## 10. Mengapa Supabase, bukan Firebase (untuk kebutuhan Anda)

- **Firebase Spark (gratis) tidak dapat menjalankan Cloud Functions** (butuh Blaze + billing account) → tidak ada tempat aman menyimpan API key Gemini.
- **Supabase Free** menyediakan Edge Functions + Postgres + Auth (email/Google) tanpa kartu (setahu saya; konfirmasi saat mendaftar) — cukup untuk proxy + kuota.
- Kekurangan Supabase Free: auto-pause 7 hari (mudah diatasi), kuota Gemini tetap batas utama.
- Alternatif tanpa backend sama sekali (API key di app) **tidak direkomendasikan**: key dapat diekstrak dari APK dan disalahgunakan. Jika terpaksa untuk demo kuliah, gunakan key khusus demo, batasi kuota di Google AI Studio, dan **cabut setelah penilaian**.

## 11. Testing

- Unit: validator, mapper JSON→model, template surat, filter kasus.
- Widget: RiskIndicatorCard, NumberedStep, LetterTypeCard, StepProgress, LetterPreview.
- Golden (opsional): 4 layar vs `docs/design/app/`, file golden di `test/goldens/`.
- Struktur `test/` mencerminkan `lib/` (mis. `lib/features/scan/...` → `test/features/scan/...`).
- Function: tes skema & kuota (`deno test`) di `supabase/functions/tests/` dengan fixture; set uji prompt (AI_PROMPTS §8).
- Integration: alur Buat Surat end-to-end dengan mock.

## 12. CI (opsional)

GitHub Actions (`.github/workflows/ci.yaml`): `flutter analyze` → `flutter test` → build apk debug; `deno lint/test` untuk functions; secret scan; cek `regulations.json` app = sumber utama.
