# SAFETY_AND_LEGAL — Disclaimer, konten hukum, dan privasi

> Dokumen ini bukan nasihat hukum. **Seorang praktisi hukum akan meninjau aplikasi sebelum dipakai** (dikonfirmasi pemilik proyek) — gerbang tinjauan ada di §8.

## 1. Posisi produk

Pranata adalah **alat bantu informasi & edukasi hukum**. Tidak menggantikan advokat/LBH/pengadilan. Setiap fitur harus
menjaga posisi ini di teks UI, prompt, dan perilaku.

## 2. Teks disclaimer baku (pakai persis, jangan dipersingkat)

- **Pendek (footer/hasil AI):**
  "Informasi ini adalah panduan dan pemahaman awal, bukan nasihat hukum profesional. Hasil AI bisa keliru — mohon periksa kembali melalui sumber resmi atau advokat/LBH."
- **Panjang (halaman Tentang di Profil):**
  "Pranata membantu Anda memahami masalah hukum secara awal dengan bahasa sederhana. Aplikasi ini tidak menggantikan advokat atau profesional hukum.
  Untuk proses di pengadilan, sebaiknya Anda didampingi advokat dari LBH terakreditasi atau Pos Bantuan Hukum (Posbakum)."
- **Surat (pratinjau/PDF — catatan kecil):**
  "Draf ini dibuat otomatis berdasarkan data yang Anda isi. Periksa kembali isinya sebelum digunakan; sesuaikan bila perlu dengan bantuan LBH/Posbakum."
- **Catatan transparansi chat (sesuai tampilan `app/02`):**
  "**Catatan Transparansi:** Jawaban AI disederhanakan dari undang-undang resmi Indonesia ({sumber}) untuk panduan awal warga. Bukan pengganti penetapan hakim pengadilan." — `{sumber}` diisi menurut topik (contoh di tampilan: "UU Ketenagakerjaan & Cipta Kerja"); bila jawaban tidak merujuk UU tertentu, kurung dihilangkan.
- **Disclaimer Beranda (sesuai tampilan `app/01`, kotak di kartu catatan):**
  "Untuk proses persidangan resmi di pengadilan, gunakan bantuan advokat resmi dari LBH terakreditasi." — disclaimer panjang di atas tetap tampil lengkap di halaman Tentang.

## 3. Aturan konten hukum

1. Konten statis (kartu kasus, template surat, kontak) harus punya `source_url` + `verified_at` + `reviewer`.
2. Angka & ambang (bunga/denda maksimum, hitungan pesangon, batas waktu) **tidak boleh** hardcode di prompt/UI; ambil dari `regulations.json` (sumber utama `supabase/functions/_shared/legal/regulations.json`; app memakai salinan hasil sync — `ARCHITECTURE.md` §3.2).
3. Hukum berubah — tambahkan `last_reviewed` dan jadwalkan tinjau berkala. Contoh area yang sering berubah: regulasi ketenagakerjaan/Cipta Kerja,
   batas bunga pinjol (OJK/AFPI), aturan perlindungan data. **Verifikasi semuanya sebelum dipakai.**
4. Daftar regulasi awal yang **perlu diverifikasi** (nama, nomor, isi terbaru) sebelum dimasukkan `regulations.json`:
   - UU No. 16 Tahun 2011 tentang Bantuan Hukum (dikutip di laporan & mockup)
   - UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi (dikutip di laporan)
   - UU No. 14 Tahun 2008 tentang Keterbukaan Informasi Publik & Pasal 28F UUD 1945 (dikutip di laporan)
   - Peraturan ketenagakerjaan (UU Ketenagakerjaan, UU Cipta Kerja & turunannya, PP tentang PHK/pesangon) — status terbaru perlu dicek
   - Aturan OJK/AFPI soal pinjaman online (POJK layanan pendanaan bersama berbasis teknologi informasi; batas manfaat ekonomi) — cek nomor & nilai terbaru
   - UU Perlindungan Konsumen (UU No. 8 Tahun 1999), UU ITE & perubahannya, ketentuan waris/agraria (UUPA, KUHPerdata/KHI sesuai konteks)
5. Jangan memberi estimasi tuntutan/putusan, peluang menang, atau strategi yang menyerempet melawan hukum.
6. Dalam kasus pidana/tahanan/kekerasan → arahkan segera ke Posbakum/LBH/polisi; tidak melakukan analisis mendalam.

## 4. Privasi & keamanan data (kejujuran klaim)

Aplikasi menampilkan "Data surat dienkripsi & terlindungi kerahasiaannya" di Cek Surat. **Klaim itu hanya boleh tampil jika benar.** Agar benar:

- Transport: HTTPS/TLS ke Supabase Edge Function (tanpa HTTP).
- Penyimpanan lokal: database lokal terenkripsi (mis. SQLCipher/`drift` + enkripsi) atau minimal file di storage privat app + kunci di Keystore.
- Server: Edge Function tidak menyimpan dokumen/chat; tidak mencatat isi di log; diproses lalu dibuang. Database hanya berisi hitungan kuota (tanpa isi).
- Pihak ketiga: isi dokumen/chat dikirim ke Google (Gemini) untuk diproses — **beri tahu pengguna** (kebijakan privasi + persetujuan satu kali saat pertama memakai Cek Surat & Tanya AI).
  **Free tier Gemini API:** pada layanan tanpa biaya, Google umumnya diizinkan memakai konten yang dikirim untuk meningkatkan produknya (setahu saya; **baca "Gemini API Additional Terms of Service" terbaru** dan pastikan). Jika berlaku,
  teks persetujuan harus jujur menyebutnya, dan pengguna disarankan **menutup/mengaburkan data pribadi** (NIK, alamat, nomor rekening) sebelum memotret surat. Jangan menjanjikan "tidak dilihat siapa pun".
- Jika belum semua terpenuhi, ubah teks menjadi klaim yang akurat, mis.:
  "Surat Anda dikirim lewat koneksi aman untuk dianalisis dan tidak disimpan di server kami."
- Minimisasi: jangan minta NIK/alamat lengkap kecuali perlu; sarankan pengguna menutup (blur) data sensitif yang tidak perlu.
- Hak pengguna: **Hapus akun & semua data** (konfirmasi jelas), ekspor draf, dan kebijakan privasi yang bisa dibaca di aplikasi.
- **Data akun (baru karena ada login):** nama, email, dan (bila login sosial) identitas dari Google. Aturan: kumpulkan seperlunya; simpan di Supabase (tabel `profiles` + Auth) dengan RLS; **jangan kirim ke Gemini**, jangan masuk log; kata sandi di-hash oleh Supabase Auth. **Persetujuan** (Syarat & Kebijakan Privasi) saat daftar **belum ada di tampilan** dan belum diputuskan (`CROSSCHECK.md` O1) → jadi butir tinjauan praktisi.
- **Tanggal lahir: tidak dikumpulkan** (keputusan pemilik proyek). Konsekuensi: usia pengguna tidak bisa diverifikasi; tanyakan ke praktisi apakah perlu pernyataan usia/persetujuan orang tua di Syarat & Ketentuan.
- **Verifikasi email dimatikan (demo):** akun bisa dibuat dengan email milik orang lain. Terima untuk demo; aktifkan sebelum dipakai sungguhan.
- **Ganti kata sandi tanpa email:** hanya untuk yang tahu kata sandi lama; pengguna yang lupa belum bisa memulihkan akun (jelaskan di Kebijakan/FAQ).
- **Login Google:** pihak ketiga ikut menerima informasi bahwa pengguna memakai Pranata. Ungkapkan di Kebijakan Privasi.
- Patuhi prinsip UU PDP: tujuan jelas, persetujuan, minimisasi, keamanan, hak penghapusan.

## 5. Klaim UI yang perlu ditinjau ulang (temuan dari mockup/laporan; **diputuskan oleh praktisi** — §8)

| Teks di mockup | Risiko | Saran |
|----------------|--------|-------|
| "100% Bebas Biaya & Sah Hukum" (Buat Surat) | "Sah hukum" bisa dipahami surat dijamin diterima/sah | Ganti mis. "100% Gratis • Format Surat Resmi" |
| "Data surat dienkripsi & terlindungi kerahasiaannya" (Cek Surat) | Klaim teknis harus benar (lihat §4); data diproses Google Gemini | Pakai teks akurat, mis. "Surat Anda dikirim lewat koneksi aman untuk dianalisis dan tidak disimpan di server kami." |
| "…ancaman pasal palsu" / "oknum" (Pendampingan Warga) | Bisa dianggap menuduh pihak tertentu | Boleh; opsional netral: "…tanpa rasa takut berlebihan" |
| Angka bunga 1,2% vs batas 0,3%/hari (AFPI/OJK) | Hanya contoh; batas berubah | Ambil dari data terverifikasi (`regulations.json`) |
| "Sita sepihak oleh debt collector merupakan tindak pidana perampasan" (Cek Surat) | Kualifikasi pidana tegas; bisa salah tergantung fakta | Ubah: "…berpotensi melanggar hukum (dapat dilaporkan)" kecuali ada dasar terverifikasi |
| "Pemberi Pinjaman Terdaftar Resmi — terverifikasi legal & memiliki izin…" | AI tak bisa memverifikasi izin dari selembar surat | Hanya tampil bila dokumen memuat bukti + saran cek di situs resmi OJK; jika tidak, tampilkan "Perlu dicek: status izin pemberi pinjaman" (kuning) |
| "Syarat wajib agar Posbakum membebaskan seluruh biaya jasa advokat" (SKTM) & "Gratis tanpa dipungut biaya retribusi" | Klaim prosedural/biaya; bisa berbeda tiap daerah | Verifikasi ke Posbakum/kelurahan; tambahkan "dapat berbeda di tiap daerah" |
| "Negara mewajibkan bantuan hukum gratis bagi masyarakat pra-sejahtera lewat Posbakum" | Umumnya benar secara garis besar (UU 16/2011) — tetap verifikasi redaksi | Cantumkan rujukan resmi di `regulations.json` |
| Ringkasan kartu kasus (Beranda): batas/hak pesangon, BPN/Kepala Desa, rekening diblokir bank, dll. | Klaim hukum/prosedur | Tinjau dosen/praktisi; simpan `verified_at` |
| Layar Daftar: tanpa kotak persetujuan Syarat/Privasi (tanggal lahir sudah dihapus) | Persetujuan data pribadi (UU PDP) | Keputusan awal: ikut tampilan (tanpa centang); **praktisi memutuskan** perlu tidaknya teks/centang persetujuan + tautan kebijakan |
| Onboarding: "Anda kebingungan dengan cara kerja hukum di Indonesia?" / "Pahami hukum Indonesia" | Janji edukasi, bukan nasihat | Aman bila tetap berposisi edukasi (sapaan sudah diseragamkan "Anda") |
| Tombol "Hubungi Pendamping LBH" | Menjanjikan layanan manusia | Sambungkan ke kontak LBH/Posbakum nyata, atau ganti "Cari LBH/Posbakum Terdekat" |
| Tanggal "24 Mei 2024" & kota "Jakarta" di pratinjau | Data statis salah | Tanggal = hari ini; kota = input pengguna |

## 6. Penanganan situasi sensitif

- **Darurat/keselamatan:** tampilkan saran hubungi 112/polisi & orang tepercaya sebelum konten hukum.
- **Krisis emosional:** respons empatik singkat + sarankan hubungi bantuan profesional/orang dekat; jangan lanjut analisis hukum rutin.
- **Anak di bawah umur / KDRT / kekerasan seksual:** arahkan ke lembaga layanan terkait (mis. layanan pengaduan perlindungan perempuan & anak — verifikasi kontak terbaru).
- **Permintaan melanggar hukum** (memalsukan dokumen, menghindari pajak/penagihan ilegal, mengintimidasi pihak lain): tolak sopan.

## 7. Kontak rujukan (verifikasi sebelum rilis; simpan di `assets/legal/contacts.json`)

Posbakum Pengadilan Negeri setempat · LBH terakreditasi (BPHN/Kemenkum) · Disnaker setempat · OJK (kontak konsumen) ·
Satgas Pemberantasan Aktivitas Keuangan Ilegal (Waspada Investasi) · Komnas HAM/KPAI/Komnas Perempuan sesuai kasus · 112 (darurat).
Isi nomor/URL **hanya** setelah dicek di situs resmi, dengan `verified_at`.

## 8. Gerbang tinjauan praktisi hukum (sebelum aplikasi dipakai)

Pemilik proyek mengonfirmasi bahwa **praktisi hukum akan meninjau aplikasi sebelum dipakai**. Ini menjawab pertanyaan terbuka soal kebenaran klaim hukum,
tetapi **tidak menggantikan** guardrail teknis (AI tidak mengarang pasal, disclaimer tetap tampil, angka hukum dari data terkonfigurasi).

**Yang diserahkan ke praktisi (paket tinjauan):**
1. Semua teks klaim di tabel §5 (keputusan: pertahankan / ubah / hapus per baris).
2. `assets/content/cases.json` (4 kartu kasus + isi halaman detail).
3. Template surat (`assets/legal/letter_templates`): Posbakum, PHK/gaji, penolakan penagihan pinjol, surat kuasa, undangan bipartit — termasuk dasar hukum yang dikutip.
4. `supabase/functions/_shared/legal/regulations.json` (sumber utama) & `assets/legal/contacts.json` (nomor/URL resmi).
5. System prompt + guardrail + set uji (`AI_PROMPTS.md` §1, §8) dan contoh jawaban AI/Cek Surat.
6. Teks disclaimer (§2) dan teks persetujuan privasi (§4).
7. **Dokumen akun:** Syarat & Ketentuan, Kebijakan Privasi (termasuk data akun, login Google, pemrosesan oleh Gemini), keputusan perlu/tidaknya persetujuan saat daftar, kebijakan usia (tanpa tanggal lahir), mekanisme hapus akun, serta dampak verifikasi email yang dimatikan.

**Aturan operasional:**
- Setiap item konten hukum punya `reviewer`, `verified_at`, `status` (`draft` | `reviewed` | `rejected`). Hanya `reviewed` yang boleh tampil di build yang dipakai pengguna sungguhan; `draft` boleh untuk demo internal dengan penanda jelas.
- Catatan praktisi disimpan (mis. `docs/review/`) dan dirujuk dari perubahan teks terkait.
- Perubahan teks hukum setelah tinjauan → tinjau ulang bagian yang berubah.
- Hasil tinjauan memperbarui §5 (klaim yang diputuskan) dan `AGENTS.md` §5 (asumsi A5).
