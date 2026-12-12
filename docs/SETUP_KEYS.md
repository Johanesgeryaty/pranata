# SETUP_KEYS — Tempat memasukkan semua kunci (Supabase, Gemini, Google OAuth)

> Kerjakan **sendiri** (agent tidak boleh memegang kunci asli). Agent hanya menulis kode yang membaca *nama variabel* di bawah.
> Prinsip: **aplikasi hanya tahu `SUPABASE_URL` + publishable/anon key.** Kunci Gemini & Client Secret Google tinggal di server (Supabase).

## 0. Ringkasan: nilai → disimpan di mana

| # | Nilai | Rahasia? | Taruh di | Dibaca oleh |
|---|-------|----------|----------|-------------|
| 1 | `SUPABASE_URL` | Tidak | `env/dev.json` | Aplikasi Flutter |
| 2 | `SUPABASE_ANON_KEY` (publishable key) | Tidak (boleh di app) | `env/dev.json` | Aplikasi Flutter |
| 3 | `GEMINI_API_KEY` | **YA** | `supabase/functions/.env` → `supabase secrets set` | Edge Function |
| 4 | `GEMINI_MODEL` | Tidak | idem | Edge Function |
| 5 | Google **Client ID** | Tidak | Dashboard Supabase → Auth → Providers → Google | Supabase Auth |
| 6 | Google **Client Secret** | **YA** | Dashboard Supabase (sama) | Supabase Auth |
| 7 | Redirect URL aplikasi | Tidak | Dashboard Supabase → Auth → URL Configuration + `AndroidManifest.xml` | Supabase Auth / app |

**Jangan pernah** memasukkan service_role/secret key Supabase atau `GEMINI_API_KEY` ke aplikasi atau ke Git.

## 1. Lembar isian (catat nilainya di tempat pribadi, BUKAN di repo)

```
Supabase project ref        : ____________________
Project URL                 : https://________________.supabase.co
Publishable/anon key        : ____________________
Gemini API key              : ____________________   (rahasia)
Gemini model                : ____________________
Google Client ID            : ____________________.apps.googleusercontent.com
Google Client Secret        : ____________________   (rahasia)
Redirect URL aplikasi       : id.ac.bsi.pranata://login-callback   (ubah bila package name berbeda)
```

## 2. Supabase (±10 menit)

- [ ] Buat akun & proyek **Free** di supabase.com (region terdekat, mis. Singapore). Catat *project ref*.
- [ ] Ambil **Project URL** dan **publishable key** (atau *anon key* pada tampilan lama) dari pengaturan API proyek.
- [ ] `cp env/example.json env/dev.json` lalu isi `SUPABASE_URL` dan `SUPABASE_ANON_KEY`.
- [ ] Authentication → Providers: aktifkan **Email** dan **Google**; Authentication → Sign In / Providers: **matikan Anonymous sign-ins**.
- [ ] Terminal di root repo:
  ```bash
  supabase login
  supabase link --project-ref <PROJECT_REF>
  supabase db push                 # menerapkan migrasi di supabase/migrations
  ```

## 3. Gemini (±5 menit)

- [ ] Buka Google AI Studio (aistudio.google.com/apikey) → **Create API key**. Catat model yang tersedia (nama model berubah — cek AI Studio terbaru).
- [ ] `cp supabase/functions/.env.example supabase/functions/.env` lalu isi `GEMINI_API_KEY` dan `GEMINI_MODEL`.
- [ ] Kirim ke Supabase & deploy:
  ```bash
  supabase secrets set --env-file supabase/functions/.env
  supabase secrets list            # pastikan GEMINI_API_KEY & GEMINI_MODEL muncul
  supabase functions deploy
  ```
- [ ] Tes lokal: `supabase functions serve` (otomatis membaca `supabase/functions/.env`).
- [ ] Opsional: batasi kuota/penggunaan kunci di AI Studio; cabut kunci demo setelah penilaian bila perlu.

## 4. Login Google — cara A (browser OAuth, default proyek ini; tanpa SHA-1)

**Google Cloud Console** (console.cloud.google.com):
- [ ] Buat project → buka **Google Auth Platform**.
- [ ] **Branding**: isi nama aplikasi & email dukungan.
- [ ] **Audience**: *External*. Selama mode *Testing*, tambahkan Gmail penguji di *Test users* (hanya mereka yang bisa login sampai dipublikasikan).
- [ ] **Data Access (Scopes)**: pastikan `openid`, `email`, `profile`.
- [ ] **Clients → Create client → Web application**. Pada *Authorized redirect URIs* tempel **Callback URL** dari halaman Supabase Auth → Providers → Google (bentuk: `https://<ref>.supabase.co/auth/v1/callback`).
- [ ] Salin **Client ID** dan **Client Secret**.

**Supabase Dashboard:**
- [ ] Authentication → Providers → **Google**: aktifkan, tempel Client ID & Client Secret, simpan.
- [ ] Authentication → **URL Configuration → Redirect URLs**: tambahkan `id.ac.bsi.pranata://login-callback`.

**Aplikasi (dikerjakan agent, Fase 2):**
- [ ] Daftarkan skema `id.ac.bsi.pranata` (host `login-callback`) di `android/app/src/main/AndroidManifest.xml`.
- [ ] `supabase.auth.signInWithOAuth(OAuthProvider.google, redirectTo: 'id.ac.bsi.pranata://login-callback')`.

> **Cara B (native, opsional):** `google_sign_in` + `signInWithIdToken`. Perlu Client ID bertipe **Android** (dengan **SHA-1** debug *dan* release), plus **Web** Client ID sebagai `serverClientId`; semua Client ID dimasukkan ke Supabase (dipisah koma). Pakai hanya bila ingin login lebih mulus.

## 5. `.gitignore` — pastikan baris ini ada

```
env/*.json
!env/example.json
supabase/functions/.env
supabase/.env
.env*
!.env.example
!supabase/functions/.env.example
*.jks
key.properties
```

## 6. Menjalankan aplikasi dengan kunci

```bash
flutter run --dart-define-from-file=env/dev.json
```
Mode tanpa backend (data tiruan): ubah `"USE_MOCK": true` di `env/dev.json`.

## 7. Uji cepat setelah semua terisi

- [ ] Daftar akun email baru → masuk → Beranda tampil.
- [ ] Login Google berhasil dan kembali ke aplikasi (uji di **perangkat nyata**).
- [ ] Tanya AI mengembalikan jawaban (artinya `GEMINI_API_KEY` terbaca Edge Function).
- [ ] Cek Surat dengan foto contoh mengembalikan hasil analisis.
- [ ] `git status` tidak menampilkan `env/dev.json` maupun `supabase/functions/.env`.

## 8. Bila kunci bocor / error umum

| Gejala | Penyebab umum | Perbaikan |
|---|---|---|
| Kunci terlanjur ke-commit/chat | Kebocoran | Buat ulang kunci (AI Studio / Google Cloud), `supabase secrets set` ulang, bersihkan riwayat Git |
| Login Google: `redirect_uri_mismatch` | Callback URL di Google ≠ Supabase | Salin ulang Callback URL dari halaman provider Supabase |
| Login Google: *access blocked* | Mode Testing, akun belum jadi *Test user* | Tambahkan Gmail di Audience → Test users |
| Browser tidak kembali ke app | Redirect URL/skema tidak cocok | Samakan `AndroidManifest`, kode `redirectTo`, dan Redirect URLs Supabase |
| Tanya AI error 5xx / "tidak ada kunci" | Secret belum di-set / typo nama | `supabase secrets list`; nama harus `GEMINI_API_KEY` |
| Respons `QUOTA_GLOBAL` / 429 | Kuota free tier Gemini habis | Tunggu reset / cek kuota di AI Studio |
| Proyek Supabase "paused" | Free plan idle 7 hari | Resume di dashboard; aktifkan keep-alive (`ARCHITECTURE.md` §9) |

*Langkah & nama menu di Google Cloud/Supabase/AI Studio bisa berubah — jika berbeda, ikuti dokumentasi resmi terbaru.*
