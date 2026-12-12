# Paket Dokumentasi Agent AI — Pranata

Folder ini berisi "otak proyek" agar agent AI (Claude Code, Cursor, Copilot, dll.) memahami aplikasi Anda dan bekerja konsisten.

## Isi

```
AGENTS.md              ← instruksi utama (dibaca agent pertama kali)
env/example.json       ← templat kunci untuk aplikasi (salin → env/dev.json)
supabase/functions/.env.example ← templat secret Edge Function (salin → .env)
CLAUDE.md              ← pointer ke AGENTS.md (khusus Claude Code)
docs/
  PRD.md               ← tujuan, persona, scope, user story, acceptance criteria
  DESIGN_SYSTEM.md     ← warna, font, komponen, tone of voice
  SCREENS.md           ← spesifikasi 4 layar + data contoh dari mockup
  ARCHITECTURE.md      ← stack, folder, alur data, backend proxy, model data
  AI_PROMPTS.md        ← system prompt, skema JSON, guardrail, set uji
  SAFETY_AND_LEGAL.md  ← disclaimer, privasi, aturan konten hukum
  TASKS.md             ← roadmap 8 fase + checklist
  SETUP_KEYS.md        ← tempat & langkah memasukkan kunci (Supabase, Gemini, Google OAuth)
  CROSSCHECK.md        ← hasil pencocokan tampilan vs dokumen + keputusan terbuka (5 putaran)
  design/brand/        ← logo PRANATA (aset resmi)
  design/app/          ← tangkapan layar aplikasi Anda (acuan visual UTAMA)
  design/mockup-awal/  ← mockup dari laporan (acuan sekunder)
```

## Cara memakai (langkah singkat)

1. Buat repo/proyek baru, salin seluruh isi folder ini ke root.
2. Baca `AGENTS.md` §5 (keputusan & asumsi). Ubah asumsi A1–A6 di sana bila tidak cocok.
3. Taruh aset asli (logo PRANATA, foto pendampingan, file Figma jika ada) di `assets/` dan `docs/design/`.
4. Isi semua kunci mengikuti **`docs/SETUP_KEYS.md`** (Supabase, Gemini, Google OAuth): salin `env/example.json` → `env/dev.json` dan `supabase/functions/.env.example` → `.env`, lalu isi nilainya. Jangan commit file berisi kunci asli.
5. Buka agent di root repo, lalu beri **satu fase per sesi** (lihat prompt di bawah).
6. Setelah tiap fase: jalankan app, bandingkan dengan mockup, tinjau kode, baru lanjut.

## Prompt pembuka (copy-paste)

**Fase 0:**
> Baca `AGENTS.md` dan semua file di `docs/`. Ringkas pemahamanmu dalam 10 baris, tanyakan langsung hal yang ambigu, lalu kerjakan **Fase 0** di `docs/TASKS.md`. Jangan mengerjakan fase lain.

**Fase berikutnya:**
> Lanjutkan **Fase N** di `docs/TASKS.md`. Ikuti `AGENTS.md` (aturan emas & Definition of Done), cocokkan UI dengan `docs/design/*` dan `docs/SCREENS.md`. Setelah selesai, centang task, jalankan `flutter analyze` & test, dan laporkan apa yang perlu saya cek.

**Untuk perbaikan UI:**
> Bandingkan layar [nama] di app dengan `docs/design/app/0X-*-full.png`. Daftar selisih visualnya, lalu perbaiki satu per satu.

## Tips

- Beri agent **satu tugas fokus** per sesi; dokumen ini sengaja dipecah agar agent hanya membaca yang perlu.
- Jika agent menebak hal hukum/angka → hentikan, minta ia merujuk `supabase/functions/_shared/legal/regulations.json` & `SAFETY_AND_LEGAL.md`.
- Perbarui dokumen setiap keputusan berubah — dokumen yang usang lebih berbahaya daripada tidak ada.
