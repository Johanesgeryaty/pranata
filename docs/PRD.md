# PRD — Pranata: Asisten Hukum Digital Berbasis AI

Sumber: laporan "Aplikasi Berbasis Hukum untuk Membantu Masyarakat Umum Non-Pakar/Non-Spesialis untuk Menavigasikan
Diri dalam Hukum Indonesia" (Mobile Programming, UBSI Tangerang).

## 1. Latar belakang singkat (alasan produk ada)

- Literasi & kesadaran hukum masyarakat masih rendah; indeks literasi digital Indonesia 3,49/5 (KOMINFO, 2022).
- ±53% masyarakat tidak tahu ada layanan bantuan hukum gratis (UU No. 16/2011) *(angka dari laporan; sitasi: Suteki et al., 2026)*.
- Hambatan: biaya advokat, administrasi (mis. SKTM), bahasa hukum rumit, kesenjangan digital antargenerasi.
- Dokumen peraturan (JDIH) berbentuk teks normatif → perlu **penjelasan kontekstual berbahasa awam**.
- Solusi: asisten AI mobile yang interaktif, terjangkau (gratis), dan ramah.

## 2. Tujuan

**Tujuan umum:** membantu masyarakat awam memahami masalah hukum, menganalisis dokumen hukum, dan menyusun dokumen
pengaduan secara mudah & terstruktur; meningkatkan literasi hukum digital; mendukung SDG 16.

**Tujuan khusus (dari laporan §1.2):**
1. Konsultasi hukum berbasis AI dengan bahasa sehari-hari.
2. Penjelasan sederhana + dasar hukum relevan bila tersedia.
3. Analisis awal dokumen (foto/PDF) dengan OCR + identifikasi klausul merugikan.
4. Pembuatan draf surat resmi/pengaduan otomatis berdasar jenis surat & data pengguna.
5. Rekomendasi tindakan awal.
6. Memastikan AI berfungsi sebagai alat bantu, bukan pengganti advokat → disclaimer jelas.

## 3. Persona

**P1 — "Bu Siti", 42, buruh pabrik, SMA.** Baru di-PHK lisan tanpa pesangon. HP Android kelas menengah-bawah, paket data
terbatas. Takut istilah hukum. Butuh langkah praktis & surat siap pakai.

**P2 — "Rian", 24, karyawan kontrak/freelancer.** Terjerat pinjol ilegal, diteror penagih. Mahir HP, panik, butuh tahu
hak & cara menolak penagihan ilegal.

**P3 — "Pak Harjo", 63, pensiunan.** Urusan waris/tanah keluarga. Kurang nyaman teknologi → teks besar, alur sederhana.

Prinsip dari persona: **bahasa awam, langkah konkret, tidak menakut-nakuti, tidak menghakimi, cepat.**

## 4. Ruang lingkup

### 4.1 In scope (MVP)
- **Topik hukum:** (1) ketenagakerjaan & PHK, (2) pinjaman online & utang piutang, (3) agraria & waris,
  (4) penipuan digital, (5) perlindungan konsumen, (6) perjanjian & dokumen hukum.
- **Platform:** mobile (Android prioritas).
- **Pengguna:** masyarakat umum tanpa latar belakang hukum.
- **Input dokumen:** foto/gambar & PDF saja.
- **Bahasa:** Indonesia.

### 4.2 Out of scope (jangan dikerjakan)
- Nasihat hukum profesional / representasi hukum / memprediksi putusan pengadilan.
- Pertemuan langsung dengan advokat, pembayaran, marketplace jasa hukum.
- Format dokumen selain gambar & PDF (mis. .docx, .xlsx).
- Topik di luar enam kategori (pidana berat, perpajakan, korporasi, dll.) → AI menolak sopan & arahkan ke LBH.
- Bahasa selain Indonesia; versi web/iOS di MVP (iOS fase lanjut).
- Fitur sosial/komunitas.

## 5. Fitur & user story

### F0 — Onboarding & Akun
- US0.1: Saat pertama membuka aplikasi, saya melihat **3 halaman onboarding** (Selamat Datang · Jangan pusing, ada kami! · Pahami hukum Indonesia) dengan indikator titik, tombol "Lanjut", "Lewati", dan panah kembali (halaman 2–3).
- US0.2: Di halaman 3 saya memilih **"Buat Akun"** atau **"Sudah punya akun? Masuk Akun!"**.
- US0.3: Saya **mendaftar** dengan Nama, Email, dan Kata Sandi (tanpa tanggal lahir, tanpa verifikasi email pada tahap demo), atau dengan akun **Google**.
- US0.4: Saya **masuk** dengan Email + Kata Sandi (opsi "Ingat Saya", "Ganti Kata Sandi" — tanpa email: email + kata sandi lama + kata sandi baru) atau dengan Google; ada tautan "Daftar Sekarang!" bila belum punya akun.
- US0.5: Dari Profil saya bisa **Keluar** dan **menghapus akun & data** saya (lihat F5).
- **AC:** validasi input dengan pesan ramah; kata sandi bisa ditampilkan/disembunyikan; sesi tersimpan antarpembukaan aplikasi; tanpa login tidak bisa masuk 4 tab utama (asumsi A1); onboarding hanya tampil sekali; error (salah kredensial, email sudah terdaftar, offline, login sosial dibatalkan) ditangani; kata sandi tidak pernah di-log; sesuai `docs/design/app/06`–`10`.

### F1 — Beranda
- US1.1: Sebagai pengguna, saya melihat sapaan & 3 layanan utama agar tahu mau mulai dari mana.
- US1.2: Saya melihat daftar "Masalah yang Sering Dialami" dengan filter kategori, agar menemukan kasus mirip milik saya.
- US1.3: Saya membuka kartu kasus → "Baca Solusi" untuk melihat dasar hukum & langkah awal (halaman detail: desain menyusul).
- US1.4: Saya melihat kartu pendampingan warga (menenangkan, info hak sama di hadapan hukum).
- **AC:** 4 kartu kasus (Agraria & Waris, Ancaman Pinjol Ilegal, Ketenagakerjaan, Penipuan Digital — teks persis di `SCREENS.md` §1);
  filter chip bekerja; setiap kartu memuat: ikon, label kategori, chip dasar hukum, judul, ringkasan, tombol "Baca Solusi ›";
  kartu catatan + disclaimer di akhir; bottom nav 4 tab; tampilan sesuai `docs/design/app/01-beranda-full.png`.

### F2 — Tanya AI ("Sahabat Keadilan")
- US2.1: Saya menceritakan masalah dengan kata-kata sendiri dan mendapat jawaban bernomor: apa yang **jangan** dilakukan,
  hak yang dimiliki, tindakan awal.
- US2.2: Di akhir jawaban, AI menawarkan surat yang relevan (mis. undangan bipartit) dengan data terisi otomatis → membuka Buat Surat.
- US2.3: Saya bisa mengetuk saran "Pertanyaan Lanjutan yang Sering Ditanyakan" (chip).
- US2.4: Saya bisa menilai jawaban (suka/tidak suka) — "Apakah penjelasan ini jelas?".
- **AC:** persona konsisten (santun, awam); respons terstruktur (sambutan empati → langkah bernomor → kotak tawaran surat → umpan balik → chip lanjutan);
  "Catatan Transparansi" tampil di bawah input; riwayat sesi tersimpan lokal; indikator mengetik; error, offline, & kuota habis ditangani;
  pertanyaan di luar lingkup ditolak sopan; sesuai `docs/design/app/02-tanya-ai-full.png`.

### F3 — Cek Surat
- US3.1: Saya memotret surat atau memilih dari **Galeri / Google Drive / File Saya** (bottom sheet "Ambil Foto dari").
- US3.2: Saya melihat hasil analisis dengan **lampu indikator**: 🔴 titik berbahaya, 🟡 klausul merugikan, 🔵 aman — langsung di layar yang sama, di bawah "Dokumen Terakhir Diperiksa".
- US3.3: Saya membaca "3 Hal Pokok yang Wajib Anda Tahu" bahasa sehari-hari (menu lipat: kewajiban utama, risiko jika telat bayar, rekomendasi tindakan).
- US3.4: Saya mendapat rekomendasi tindakan jelas (mis. "JANGAN tanda tangani sebelum…").
- US3.5: Saya bisa langsung bertanya ke AI soal surat tersebut ("Tanya Asisten AI Mengenai Surat Ini").
- US3.6: Saya melihat "Dokumen Terakhir Diperiksa" untuk membuka ulang hasil.
- **AC:** foto + tips kualitas; kompres & validasi ukuran/format; OCR → analisis; dokumen dikategorikan otomatis
  (mis. Utang Piutang); hasil disimpan lokal; tiap temuan memuat kutipan klausul + penjelasan + dasar hukum (bila ada) +
  saran; kartu 🔵 "aman" hanya untuk hal yang benar-benar terbukti dari teks dokumen; disclaimer "kemungkinan salah, verifikasi ke sumber resmi";
  sesuai `docs/design/app/03-cek-surat-full.png`.

### F4 — Buat Surat
- US4.1: Saya memilih jenis surat dari daftar kartu vertikal: Permohonan Pengacara Gratis (Posbakum), Pengaduan Pemotongan Gaji/PHK,
  Penolakan Penagihan Ilegal Pinjol, Surat Kuasa Dokumen Keluarga, atau Surat Undangan Perundingan Bipartit. Bipartit tampil sebagai kartu kelima setelah Surat Kuasa Dokumen Keluarga; tangkapan `04-buat-surat-full.png` masih menampilkan empat kartu.
- US4.2: Saya mengisi formulir **4 langkah** dengan indikator progres. Langkah 1 "Data Diri & Cerita Masalah": nama sesuai KTP, nomor WhatsApp/HP, cerita masalah singkat (diketik; tidak ada input suara), dan pertanyaan SKTM.
- US4.3: Saya menjawab status SKTM (Sudah Punya / Belum Punya-Baru Mau Buat / Bantu Saya Buat Surat Pengantar RT/RW) dan melihat "Panduan Mengurus SKTM di Kelurahan" (3 langkah).
- US4.4: Saya melihat **"Pratinjau Draf Surat Otomatis"** (font mesin tik) yang terisi realtime, dengan badge "Tinggal Tanda Tangan".
- US4.5: Saya menekan "Lanjutkan & Lihat Surat Siap Unduh" lalu mengunduh PDF / mencetak (tidak ada tombol kirim WhatsApp di tampilan final); tombol "Butuh Bantuan Mengisi? Hubungi Pendamping LBH" bila kesulitan.
- US4.6: Setelah Unduh PDF berhasil atau Cetak mengembalikan sukses, saya memilih sendiri **Selesai** (reset draf lalu Beranda) atau **Buat Surat Lagi** (reset ke awal Buat Surat). Batal/gagal tidak menghapus draf; draf yang belum selesai tetap dipulihkan saat berpindah tab.
- **AC:** template tetap per jenis surat (AI hanya merapikan narasi kronologi & menyarankan status ekonomi); validasi input; draf bisa diedit; PDF A4
  rapi; rujukan dasar hukum dari data terverifikasi; tanggal dinamis; disclaimer pada pratinjau/PDF; sesuai `docs/design/app/04-buat-surat-full.png`.
  Langkah 2–4 mengikuti asumsi A2 di `AGENTS.md` §5.

### F5 — Profil (ikon di header)
- Minimal MVP: halaman sederhana (nama & email akun, riwayat, **Keluar**, **hapus akun & data**, tentang & disclaimer, kebijakan privasi). **Ada login** (asumsi A1 di `AGENTS.md` §5); halaman Profil belum didesain — buat minimal selaras gaya dan minta persetujuan.

## 6. Persyaratan non-fungsional

| Area | Target |
|------|--------|
| Performa | Respons AI pertama ≤ 8 dtk (indikator loading); UI 60 fps; cold start ≤ 3 dtk |
| Offline | Beranda, riwayat, draf tersimpan tetap bisa dibuka; fitur AI menampilkan pesan offline yang ramah |
| Keamanan | HTTPS saja; secret di server; rate limit; tanpa logging konten pengguna di server |
| Privasi | Data lokal secara default; hapus data 1 ketukan; patuh prinsip UU PDP (UU 27/2022) |
| Aksesibilitas | Font skala sistem, kontras AA, target 48dp, label semantik, tidak bergantung warna saja |
| Kompatibilitas | Android 8+ (API 26+) |
| Biaya | **Free plan penuh** (Supabase Free + Gemini free tier): kompres gambar, batasi riwayat ke model (12 pesan), kuota harian per pengguna, tanpa layanan wajib-bayar |

## 7. Metrik keberhasilan (untuk laporan/demo)

- Tugas selesai: pengguna uji bisa menghasilkan surat PDF < 3 menit.
- Skor kejelasan jawaban (tombol suka) ≥ 70% positif pada uji pengguna kecil.
- SUS (System Usability Scale) ≥ 68.
- 0 temuan secret bocor; 100% jawaban AI memuat disclaimer.

## 8. Risiko & mitigasi

| Risiko | Mitigasi |
|--------|----------|
| AI berhalusinasi pasal/angka | Guardrail prompt, data hukum terkurasi, field `confidence`, disclaimer, tombol "verifikasi di sumber resmi" |
| Pengguna menganggap ini nasihat hukum final | Disclaimer berulang; CTA ke Posbakum/LBH; nada "pemahaman awal" |
| Kebocoran data sensitif (KTP, kontrak) | Proxy aman, tanpa log konten, data lokal, opsi hapus, minimisasi |
| OCR buruk pada foto buram | Panduan foto, deteksi kualitas, minta ulang |
| Kuota Gemini free tier habis / Supabase di-pause | Kuota per user, pesan "layanan sedang ramai", resume project sebelum demo, keep-alive (ARCHITECTURE §9) |
| Regulasi berubah | Data hukum berversi + `verified_at`, jadwal review |
| Data akun (nama, email) menambah kewajiban privasi | Minimisasi (tanpa tanggal lahir), hapus akun, tinjauan praktisi atas kebijakan privasi, persetujuan & batas usia (`SAFETY_AND_LEGAL.md` §4, §8) |
| Login Google bergantung konfigurasi pihak ketiga (Google Cloud OAuth); pemulihan kata sandi lewat email butuh SMTP | Siapkan OAuth lebih awal (TASKS Fase 3); login email = jalur utama; pemulihan lupa-sandi ditunda (demo) |
