# SCREENS — Spesifikasi per layar

**Sumber kebenaran visual:** tangkapan layar aplikasi di `docs/design/app/` (scroll penuh per layar). Kanvas 4 layar utama 414 px dan Cek Surat 490 px, tetapi **isi layarnya sama-sama ±390 px** (x 12–401; sisa kanvas transparan) — jadi Cek Surat tidak lebih lebar dari layar lain. Layar Onboarding/Login/Daftar 390 px. Jangan mengunci ukuran piksel; ikuti proporsi.
`docs/design/mockup-awal/` adalah mockup versi laporan (acuan sekunder; bila berbeda, **`app/` menang**).
Komponen bernama merujuk `DESIGN_SYSTEM.md` §6. Rute (go_router): `/onboarding`, `/login`, `/register`, `/change-password`, `/home`, `/chat`, `/scan`, `/letters`, `/profile`. Layar masuk (Onboarding/Login/Daftar) → `06`–`10` di `docs/design/app/`. Tangkapan Buat Surat kini 3140 px dan Daftar 1016 px tingginya.

Semua teks di bawah disalin dari tampilan aplikasi. Simpan teks di file string/konstanta, bukan hardcode di widget.

---

## 0. Kerangka global

- Header: logo **PRANATA** (aset gambar `docs/design/brand/logo-pranata.png`, PNG transparan 304×155, kiri) + avatar profil bulat biru tua dengan ikon orang (kanan) → `/profile`.
- Bottom nav 4 item (ikon + label): **Beranda · Tanya AI · Cek Surat · Buat Surat**. Aktif = biru tua (`primary`) ikon & label; tidak aktif = abu gelap.
- Latar layar `#FAF8FF`. Konten scroll di antara header dan bottom nav. State tiap tab dipertahankan.
- Header & bottom nav berlatar sangat terang dengan bayangan halus; ikon bottom nav: rumah, dua gelembung chat, bingkai pindai dokumen, dokumen-pensil.
- Deep link internal: Tanya AI → `/letters?type=<id>&prefill=<json>`; Cek Surat → `/chat?context=doc:<id>`.

---

## 0A. Onboarding & Autentikasi — `app/06`–`10`

**Alur:** buka aplikasi → bila belum ada sesi & onboarding belum selesai → `/onboarding` → `/login` atau `/register` → `/home`. Bila ada sesi → langsung `/home`. Router memakai *redirect guard* yang mengikuti status auth Supabase (`onAuthStateChange`): tab utama hanya bisa dibuka bila sudah login (asumsi A1).
Latar ketiga jenis layar ini **putih polos** (bukan `#FAF8FF`). Lebar tangkapan 390 px.

### A. Onboarding (`/onboarding`) — `app/06`, `07`, `08`
Struktur sama di tiap halaman: area ilustrasi (atas) · judul biru tua tebal rata tengah · deskripsi abu rata tengah · **indikator 3 titik** (aktif biru tua, tidak aktif biru pucat) · baris aksi bawah.

| Hal. | Atas | Judul | Deskripsi | Aksi bawah |
|---|---|---|---|---|
| 1 | Logo PRANATA besar (aset `logo-pranata.png`); **tanpa** panah kembali | **Selamat Datang di Pranata!** | "Anda kebingungan dengan cara kerja hukum di Indonesia? Ayo masuk aplikasi untuk memulai memahaminya!" | kiri "Lewati" (biru pudar) · kanan **"Lanjut"** (biru tua tebal) |
| 2 | Panah kembali (kiri atas) + ilustrasi: orang dengan dua topeng (senang & sedih) | **Jangan pusing, ada kami!** | "Kami bisa membantu Anda untuk membuat surat resmi serta menganalisis surat yang sudah ada!" *(tangkapan menulis "anda" huruf kecil; di app pakai "Anda" sesuai EYD & K8)* | "Lewati" · **"Lanjut"** |
| 3 | Panah kembali + ilustrasi: pelajar berkacamata membaca buku di depan laptop, dengan awan ikon sains di belakang | **Pahami hukum Indonesia** | "Gunakan chatbot AI kami untuk memahami lebih lanjut mengenai hukum - hukum di Indonesia!" | tombol biru tua lebar **"Buat Akun"** → `/register`; di bawahnya "Sudah punya akun? **Masuk Akun!**" → `/login` |

**Perilaku:** geser atau "Lanjut" memindah halaman; panah kembali ke halaman sebelumnya; "Lewati" → `/login` *(keputusan K5)*; tampil sekali (flag lokal `onboarding_done`).
**Catatan teks:** sapaan di seluruh aplikasi **"Anda"** (keputusan K8) — tangkapan `06` dan `07` sudah diperbarui. Tulisan "hukum - hukum" di halaman 3 disalin persis dari tangkapan layar (belum diputuskan diperbaiki).
**Aset:** ilustrasi karya tim sendiri (tanpa kewajiban atribusi). **Saat ini hanya ada tangkapan layar**; file asli diminta kemudian — sementara pakai potongan tangkapan layar atau placeholder.

### B. Login (`/login`) — `app/09-login.png`
Dari atas: panah kembali (kiri) + logo PRANATA kecil (tengah) · ilustrasi pria dengan kaca pembesar & dokumen (warna teal/biru, sama dengan Daftar) · judul biru tua tebal 2 baris rata tengah **"Sudah punya akun? / Ayo masuk ke aplikasi!"**.
Label field di Login berwarna abu gelap (di Daftar biru tua — dibiarkan sesuai tampilan).
1. Label **Email** — field putih keabuan (`authField`) berbingkai tipis abu muda, ikon amplop kiri, placeholder "Masukkan Email Anda".
2. Label **Kata Sandi** — ikon gembok kiri, ikon mata-coret kanan (tampil/sembunyikan), placeholder "Masukkan Kata Sandi Anda".
3. Baris: kotak centang **"Ingat Saya"** (kiri) · tautan **"Ganti Kata Sandi"** (kanan, biru tua).
4. Tombol biru tua lebar **"Masuk"**.
5. Pemisah garis titik-titik dengan teks **"Atau"**; satu tombol ikon di tengah: logo resmi **Google** (huruf "G" berwarna tanpa latar), area sentuh ≥ 48dp. **Tidak ada login Facebook** (K14).
6. "Belum punya akun? **Daftar Sekarang!**" (rata tengah; tautan biru tua tebal) → `/register`.
**Perilaku:** validasi email & kata sandi tidak kosong; "Masuk" → `signInWithPassword`; berhasil → `/home`. "Ingat Saya" *(keputusan K9)*: tercentang = sesi dipertahankan; tidak tercentang = keluar otomatis saat aplikasi ditutup. "Ganti Kata Sandi" → `/change-password` (lihat §D; **tanpa email**, keputusan K10). Google → OAuth lalu kembali ke app lewat deep link.
**State:** memuat (tombol nonaktif + indikator), kredensial salah, email belum diverifikasi, offline, OAuth dibatalkan/gagal.

### C. Daftar (`/register`) — `app/10-daftar.png`
Header, ilustrasi, dan pemisah/tombol sosial sama dengan Login. Judul **"Belum punya akun? / Ayo daftarkan sekarang!"**. Label field berwarna biru tua tebal.
1. **Nama** — placeholder "Masukkan Nama Anda" *(tanpa ikon kiri, berbeda dari field lain)*.
2. **Email** — ikon amplop, "Masukkan Email Anda".
3. **Kata Sandi** — ikon gembok + mata-coret, "Masukkan Kata Sandi Anda".
4. Tombol biru tua lebar **"Buat Akun"**; lalu "Atau" + tombol Google.
> Hanya 3 field — **tanpa Tanggal Lahir** (K6), sesuai tangkapan `10-daftar.png` terbaru.

**Tidak ada** (sesuai tampilan): tautan "Sudah punya akun? Masuk" (kembali lewat panah) dan kotak persetujuan Syarat/Privasi (belum diputuskan — lihat `CROSSCHECK.md` O1). **Verifikasi email tidak wajib** pada tahap demo (K11), jadi tidak ada layar "cek email".
**Validasi (usulan):** nama ≥ 3 huruf; email valid; kata sandi ≥ 8 karakter.
**Perilaku:** `signUp(email, password, data:{full_name})`. *Confirm email* di Supabase **dimatikan** (demo) → setelah daftar pengguna langsung masuk ke `/home`. Pendaftar Google: nama & email diambil dari akun Google, tidak ada langkah tambahan.

### D. Ganti Kata Sandi (`/change-password`) — *belum ada tangkapan layar; dirancang minimal (K10)*
Dibuka dari tautan "Ganti Kata Sandi" di Login. Pakai `AuthScaffold` (panah kembali, logo, tanpa ilustrasi besar bila perlu agar muat) dan komponen yang sama dengan Login.
Judul: **"Ganti Kata Sandi"** *(usulan teks)*. Field (semua `PasswordField`, kecuali Email):
1. **Email** — "Masukkan Email Anda"
2. **Kata Sandi Lama** — "Masukkan Kata Sandi Lama Anda"
3. **Kata Sandi Baru** — "Masukkan Kata Sandi Baru Anda" (min. 8 karakter)
4. **Ulangi Kata Sandi Baru**
Tombol biru tua lebar **"Simpan Kata Sandi Baru"**.
**Perilaku (tanpa email):** `signInWithPassword(email, kataSandiLama)` untuk membuktikan pemilik akun → `updateUser(password: baru)` → `signOut` → kembali ke `/login` dengan pesan sukses "Kata sandi berhasil diganti. Silakan masuk kembali."
**Validasi/error:** konfirmasi tidak sama; kata sandi baru sama dengan lama; "Email atau kata sandi lama salah." (jangan membedakan penyebabnya); offline.
**Batasan (jujur untuk demo):** pengguna yang **lupa** kata sandi lamanya belum bisa memulihkan akun; pemulihan lewat email (`resetPasswordForEmail`) ditunda sampai SMTP siap. **Jangan** membuat fitur "email + kata sandi baru" tanpa bukti kepemilikan akun — itu membuka pengambilalihan akun. Akun yang masuk lewat Google tidak memiliki kata sandi, jadi tidak memakai layar ini.

---

## 1. Beranda (`/home`) — `app/01-beranda-full.png`

Urutan dari atas:

1. **Hero banner** (gradasi biru, radius besar, shadow): badge pill transparan dengan ikon verifikasi kuning
   "Bantuan Hukum Terbuka & Ramah"; judul putih tebal **"Halo Warga, Apa yang Sedang Membebani Pikiran Anda?"**;
   subteks "Semua orang berhak mengerti hukum tanpa rasa takut dan tanpa biaya mahal. Kami temani langkah Anda."; watermark timbangan di kanan bawah.
2. **Seksi "Layanan Bantuan Terbuka"** (ikon grid titik 3×3 di kiri judul; tanpa teks kanan):
   - Grid 2 kolom kartu putih berbingkai tipis, ikon di kotak rounded + panah ↗ kanan atas:
     - ikon kuning (edit dokumen): **Bikin Surat Laporan** — "Format aduan resmi, panduan isi mudah" → tab Buat Surat
     - ikon biru muda (scan dokumen): **Cek & Foto Surat** — "Analisis pasal & cek potensi jebakan" → tab Cek Surat
   - Kartu lebar: ikon chat biru muda, **Tanya Hukum Santai** — "Ubah pasal rumit jadi obrolan santai & solusi cepat", CTA **"Mulai →"** → tab Tanya AI.
3. **Kartu Pendampingan Warga** (latar lavender `surfaceTint2`, foto persegi rounded di kiri): label kecil biru "Pendampingan Warga";
   judul **"Hak Anda Sama di Hadapan Hukum"**; teks "Jangan biarkan oknum menakut-nakuti Anda dengan ancaman pasal palsu." (informasi saja, tidak interaktif).
4. **Seksi "Masalah yang Sering Dialami"** (ikon kaca pembesar + grafik kuning-cokelat di kiri judul):
   - Chip filter scroll horizontal: **Semua Masalah** (aktif: biru tua, teks putih) · **Pinjol & Utang** · **Kerja & Gaji** · … (tidak aktif: latar lavender `surfaceTint2`, teks abu gelap) (chip lain mengikuti kategori; potong di tepi layar menandakan bisa digeser).
   - Daftar **CaseCard** (kartu putih; kiri: ikon bulat berwarna; atas: label kategori berwarna + chip dasar hukum lavender berteks abu gelap di kanan; judul tebal; ringkasan; "Baca Solusi ›" rata kanan bawah):

| Urutan | Ikon (warna) | Label kategori (warna teks) | Chip dasar hukum | Judul | Ringkasan |
|---|---|---|---|---|---|
| 1 | pegunungan/lahan (biru muda) | Agraria & Waris (biru) | Hukum Adat & Perdata | Sengketa Batas Tanah & Hak Waris Keluarga | Hindari ribut fisik. Mintalah mediasi resmi di hadapan Kepala Desa/Lurah dan Badan Pertanahan Nasional (BPN) setempat. |
| 2 | telepon-dicoret (merah muda) | Ancaman Pinjol Ilegal (merah) | UU PDP & OJK | Pinjaman Online Menagih Kasar & Teror Kontak | Penagih dilarang menyebarkan data pribadi Anda ke nomor lain. Anda berhak menolak teror dan melapor ke Satgas Waspada Investasi. |
| 3 | kartu ID (kuning) | Ketenagakerjaan (kuning-cokelat) | UU Cipta Kerja | Di-PHK Sepihak Tanpa Diberikan Uang Pesangon | Pekerja tetap dan kontrak memiliki hak atas pesangon atau uang kompensasi kerja. Perusahaan tidak boleh memecat tanpa alasan sah. |
| 4 | keranjang belanja (biru muda) | Penipuan Digital (biru) | UU ITE & KUHP | Tertipu Belanja Online atau Arisan Bodong | Rekening penipu bisa diblokir oleh pihak bank sebelum uang ditarik bila Anda segera membawa bukti percakapan dan transfer. |

   Simpan sebagai `assets/content/cases.json` (field: id, category, categoryLabel, iconKey, tone, legalChip, title, summary, detail{…}).
   > ⚠ Teks ringkasan/chip di atas adalah klaim hukum. Sebelum rilis publik harus ditinjau (lihat `SAFETY_AND_LEGAL.md` §3, §5).
   "Baca Solusi ›" → `/cases/:id` (halaman detail yang **belum ada desainnya**: buat sederhana — ringkasan, hak Anda, langkah awal, dasar hukum, CTA "Tanya AI soal ini" & "Buat surat terkait". Minta persetujuan sebelum mendesain ulang).
5. **Kartu catatan** (kartu putih): ikon "i" cokelat + judul **"Catatan Penuh Kebaikan dari Tim Keadilan Terbuka"**;
   teks "Aplikasi ini dibuat khusus untuk mempermudah pemahaman awal masalah hukum Anda secara mandiri. Kami meringankan beban pikiran Anda dengan pengetahuan dasar yang benar.";
   kotak lavender `surfaceTint2` dengan ikon perisai: **"Untuk proses persidangan resmi di pengadilan, gunakan bantuan advokat resmi dari LBH terakreditasi."**
   > Teks di kartu ini mengikuti tampilan dan berfungsi sebagai disclaimer Beranda. Teks disclaimer panjang baku (`SAFETY_AND_LEGAL.md` §2) tampil lengkap di halaman Tentang (Profil).

**State:** konten statis lokal → tidak perlu loading; filter tanpa hasil → pesan kosong ramah.
**AC:** filter chip memfilter kartu; semua teks dari JSON/konstanta; disclaimer tampil; tampilan cocok dengan `app/01-beranda-full.png`.

---

## 2. Tanya AI (`/chat`) — `app/02-tanya-ai-full.png`

Urutan dari atas:

1. **PersonaHeader** (kartu `surfaceTint` lembut): avatar bulat biru tua ikon headset + titik kuning kecil; **"Sahabat Keadilan"** (biru, tebal);
   "● Bahasa Santun & Awam"; kotak dalam dengan ikon perisai: "Pendamping hukum pribadi. Bebas istilah rumit, langsung solusi."
2. **Pemisah sesi** (chip pill di tengah): "Hari Ini • Sesi Konsultasi Kerja" (judul sesi = kategori terdeteksi).
3. **Gelembung pengguna** (kanan, biru terang `userBubble`, teks biru tua, sudut membulat, ekor kanan atas rata): label di atas rata kanan "Pertanyaan Anda" + ikon orang dalam lingkaran;
   isi contoh: "Pak/Bu, saya kerja di pabrik 2 tahun tapi tiba-tiba disuruh berhenti tanpa pesangon dan surat resmi. Saya harus bagaimana?";
   meta bawah: "09:41 WIB • Terbaca ✓✓".
4. **Jawaban AI**: label dengan ikon robot "Jawaban Sahabat Keadilan" (biru). Kartu putih berisi:
   - Kotak sambutan `surfaceTint` dengan ikon smiley: **"Jangan panik ya**, Anda tidak sendirian. Mari kita amankan hak Anda langkah demi langkah secara sederhana:"
   - Langkah bernomor (lingkaran biru muda berangka + judul biru tebal + isi abu):
     1. **Jangan Tanda Tangani Surat Apapun Dulu** — Tolak halus jika diminta menandatangani formulir *"Pengunduran Diri Sukarela"*. Jika Anda tanda tangan itu, Anda bisa kehilangan hak pesangon.
     2. **Anda Punya Hak Uang Pesangon** — Karena sudah bekerja 2 tahun, menurut aturan ketenagakerjaan resmi Anda berhak menerima **Uang Pesangon** dan **Penghargaan Masa Kerja**. *(bold dalam isi didukung → render Markdown ringan)*
     3. **Langkah Awal: Musyawarah Bipartit** — Ajak pimpinan bicara resmi secara damai. Buat surat undangan pertemuan resmi. Ini bukti sah pertama Anda jika urusan berlanjut ke dinas.
   - **LetterOfferBox** (kuning): ikon bohlam + **"Bantuan Langsung Tanpa Ribet"**; "Kami bisa buatkan contoh surat undangan Bipartit langsung dengan nama pabrik Anda dalam 1 menit:"; tombol biru tua lebar ber-ikon **"Buat Surat Bipartit Sekarang"**.
   - Baris umpan balik: "Apakah penjelasan ini jelas?" + 2 tombol ikon jempol atas/bawah (garis, kecil, latar lavender membulat).
   - Meta di bawah kartu: "09:42 WIB • Dihitung otomatis".
5. **Pertanyaan lanjutan untuk AI**: ikon + teks **"Tanyakan lebih lanjut kepada Sahabat Keadilan:"** (abu, tidak tebal); chip pill lavender `safeContainer` horizontal ber-ikon (help/clock), teks tebal gelap. Setiap chip merupakan pertanyaan yang pengguna ajukan kepada AI (mis. "Bagaimana cara lapor ke Disnaker?"), bukan pertanyaan AI kepada pengguna. Saat dipilih, teks chip dikirim sebagai pesan pengguna baru. Dihasilkan AI (`followUps`).
6. **Kolom input** (kartu putih): field lavender placeholder **"Tanyakan masalah Anda disini"** + tombol kirim persegi-bulat biru tua ikon pesawat kertas.
7. **Catatan Transparansi** (kotak lavender `surfaceTint2`, ikon ⓘ): **"Catatan Transparansi:** Jawaban AI disederhanakan dari undang-undang resmi Indonesia (UU Ketenagakerjaan & Cipta Kerja) untuk panduan awal warga. Bukan pengganti penetapan hakim pengadilan." — bagian dalam kurung berubah menurut topik/sumber jawaban.

**Disclaimer (tambahan wajib, tidak ada di tangkapan layar):** tiap kartu jawaban AI memuat disclaimer pendek baku (`SAFETY_AND_LEGAL.md` §2) sebagai teks kecil abu di bawah baris umpan balik — selaras gaya, tidak mengubah susunan lain.
**Catatan implementasi:** pada tangkapan layar, input dan catatan berada di akhir konten. Implementasi boleh **mem-pin input di atas bottom nav** (perilaku chat standar) dengan tampilan sama; catatan transparansi tetap di akhir daftar pesan/di bawah input.
**Konteks dokumen:** bila chat dibuka dari Cek Surat, tampilkan kartu di bawah PersonaHeader berisi judul dokumen, kategori, dan jumlah temuan merah/kuning/biru (ikon + angka/label), tombol ✕ untuk melepas konteks, lalu 2–3 chip pertanyaan awal khusus dokumen. Chip hanya memanggil AI jika dipilih; chat tidak mengirim pertanyaan otomatis. Sediakan aksi **"Percakapan baru"**. Sesi dan konteks disimpan bersama di Drift per akun; membuka dokumen yang sama membuka sesi terbaru untuk dokumen itu. `docContext` terstruktur dikirim setiap request selama aktif, tanpa isi mentah/foto atau identitas pengguna.
**Perilaku:**
- Kirim → bubble pengguna muncul → indikator mengetik → render `ChatAnswer` (JSON terstruktur, lihat `AI_PROMPTS.md` §3) ke komponen di atas.
- Meta pengguna "Terbaca" muncul setelah server menerima; meta AI "Dihitung otomatis" (label tetap).
- Riwayat sesi disimpan lokal; maks 12 pesan terakhir dikirim sebagai konteks.
- Sesi dokumen memakai ID tetap per dokumen dan menyimpan konteks bersama sesi di Drift terpisah per akun. **Percakapan baru** membuat sesi lain untuk dokumen yang sama; membuka dokumen kembali memilih sesi terbaru. Setiap permintaan `chat` mengirim konteks ringkas aktif (judul, kategori, temuan, dan id regulasi bila ada), tanpa teks/foto mentah atau nama, nomor telepon, dan alamat pengguna. Melepas konteks memperbarui sesi lokal sehingga request berikutnya tidak menyertakan `docContext`.
- "Buat Surat Bipartit Sekarang" → `/letters` tipe `bipartite_invitation` dengan `prefill` (mis. nama perusahaan bila disebut). Data awal dikirim sebagai route extra agar isi cerita tidak perlu masuk ke URL; deep link lama dengan `prefill` JSON tetap didukung.
- Di luar lingkup / darurat → balasan khusus (lihat AI_PROMPTS).
**State:** kosong (sapaan + 3–4 contoh pertanyaan — *belum didesain, buat sederhana & minta persetujuan*), mengetik, error + coba lagi, offline, kuota harian habis.

---

## 3. Cek Surat (`/scan`) — `app/03-cek-surat-full.png`, `app/05-bottomsheet-pilih-file.png`

Satu layar scroll; **hasil analisis tampil inline** di bawah "Dokumen Terakhir Diperiksa" (kartu dokumen yang terbuka), bukan layar terpisah.

1. Badge pill biru muda berikon perisai: "Pemeriksa Dokumen Terbuka"; judul **"Pindai & Cek Surat Berbahaya"**;
   subteks "Periksa kontrak kerja, surat utang pinjol, atau somasi. Kenali jebakan bahasa hukum rumit secara instan."
2. **UploadPanel** (kartu `surfaceTint`): lingkaran ikon scan (latar lavender); **"Foto atau Masukkan Surat Anda"**;
   "Pastikan tulisan di lembaran surat terlihat terang, tidak buram, dan mudah terbaca.";
   tombol utama biru tua lebar ber-ikon kamera **"Ambil Foto Surat dengan Ponsel"**;
   tombol sekunder `surfaceTint2` ber-ikon unggah **"Pilih dari Galeri atau File PDF"**;
   baris ikon gembok (olive) + teks rata tengah: "Data surat dienkripsi & terlindungi kerahasiaannya" *(klaim — lihat SAFETY_AND_LEGAL §4)*.
3. **Bottom sheet "Ambil Foto dari"** (muncul saat "Pilih dari Galeri atau File PDF" ditekan; latar putih; judul besar kiri, tombol ✕ kanan): tiga pilihan ikon besar berlabel, sejajar — **Galeri** · **Google Drive** · **File Saya**. *Ikon Galeri & File Saya di tangkapan mirip ikon aplikasi iOS; di Android pakai ikon sendiri/Material (Google Drive boleh logo resmi).* Implementasi: Galeri → `image_picker`; File Saya / Google Drive → `file_picker` (Drive tersedia lewat sistem berkas Android bila terpasang).
4. Baris header: ikon dokumen-pindai + **"Dokumen Terakhir Diperiksa"** (2 baris) + waktu relatif kanan abu ("2 menit yang lalu").
5. **Kartu hasil** (putih, memuat):
   - ikon dokumen di kotak biru muda (kiri atas); badge pill biru muda "✓ Selesai Dianalisis"; "Kategori: Utang Piutang" (abu); judul besar **"Surat Perjanjian Pinjaman Tunai Koperasi"** (tidak tebal).
   - Baris: **"Lampu Indikator Keamanan Dokumen"** + kanan teks merah ber-ikon peringatan "1 Titik Berbahaya" (ringkasan jumlah merah).
   - **RiskIndicatorCard** (urut: merah → kuning → biru; ikon bulat penuh di kiri; di kanan: chevron › pada kartu merah & kuning, **ikon centang lingkaran** pada kartu biru):
     - 🔴 (latar `dangerContainer` merah muda, ikon "!" di lingkaran merah, judul & isi merah tua) **"Peringatan: Bunga Denda Melampaui Batas Wajar"** — "Denda keterlambatan tertera 1.2%/hari (Batas wajar aturan AFPI/OJK maksimal 0.3%/hari). Klausul ini berpotensi mencekik peminjam."
     - 🟡 (latar kuning `cautionContainer`, ikon segitiga di lingkaran olive, teks cokelat tua) **"Klausul Pelepasan Hak Data Kontak Pribadi"** — "Pasal 7 menyatakan Anda memberi izin menghubungi kontak keluarga/teman jika telat bayar. Hak privasi Anda ditarik secara sepihak."
     - 🔵 (latar lavender `safeContainer`, ikon centang di lingkaran biru tua, judul gelap & isi abu) **"Pemberi Pinjaman Terdaftar Resmi"** — "Badan hukum terverifikasi legal dan memiliki izin operasional simpan pinjam aktif dari otoritas terkait."
   - **"3 Hal Pokok yang Wajib Anda Tahu"** + label kanan biru "Bahasa Sehari-hari"; tiga accordion (lavender `surfaceTint2`, nomor di lingkaran biru muda, chevron bawah = tertutup / atas = terbuka):
     1. "Apa Kewajiban Utama Anda?" (tertutup)
     2. "Apa Risikonya Jika Telat Bayar?" (terbuka): "Hukum Indonesia melarang sita paksa motor, barang rumah tangga, atau intimidasi verbal di luar putusan resmi pengadilan." + kotak putih ikon palu: "Sita sepihak oleh penagih utang lapangan (debt collector) merupakan tindak pidana perampasan."
     3. **"Rekomendasi Tindakan Kami"** (accordion kuning pucat `cautionSoft`, ikon "!" di lingkaran olive **menggantikan nomor 3**, terbuka): kotak putih ikon ⊖ merah — **"JANGAN tanda tangani** sebelum meminta penghapusan klausul akses kontak darurat keluarga dan meminta denda harian diturunkan sesuai batas wajar OJK."
6. Tombol biru tua lebar ber-ikon chat: **"Tanya Asisten AI Mengenai Surat Ini"** → `/chat?context=doc:<id>`.
7. **Disclaimer (tambahan wajib, tidak ada di tangkapan layar):** di akhir kartu hasil, teks kecil abu disclaimer pendek baku (`SAFETY_AND_LEGAL.md` §2).

**Alur teknis:** pilih sumber → validasi (jpg/png/pdf, ukuran) → kompres → kirim ke Edge Function → OCR → analisis (JSON) → simpan lokal → kartu hasil tampil. Detail di `ARCHITECTURE.md` & `AI_PROMPTS.md` §4.
Kartu konteks dokumen berada di bawah PersonaHeader pada Tanya AI: judul dokumen, kategori, jumlah temuan merah/kuning/biru dengan ikon dan label, serta tombol ✕ untuk melepas konteks. Tampilkan 2–3 chip pertanyaan awal khusus dokumen (misalnya "Apa risiko terbesar di surat ini?" dan "Apa yang sebaiknya saya lakukan?"). Membuka chat tidak memanggil AI otomatis. Tombol **"Tanya Asisten AI Mengenai Surat Ini"** membuka `/chat?context=doc:<id>` dan meneruskan ID serta ringkasan analisis terstruktur lewat route extra.

**Peringatan konten (jangan ditiru mentah dari mockup):**
- Angka 1,2% vs 0,3%/hari, pernyataan "tindak pidana perampasan", dan "terdaftar resmi" hanyalah **contoh**. AI tidak dapat memverifikasi izin OJK dari selembar surat; kartu biru "aman" hanya boleh muncul bila dokumen memuat bukti (mis. nomor izin) **dan** dengan saran "cek di situs resmi OJK". Lihat `SAFETY_AND_LEGAL.md` §5.
**State:** izin kamera ditolak, gambar buram/gelap, OCR kosong, bukan dokumen hukum, file terlalu besar, timeout, offline, kuota harian habis, daftar "Dokumen Terakhir" kosong (*belum didesain*).

---

## 4. Buat Surat (`/letters`) — `app/04-buat-surat-full.png`

Satu halaman scroll panjang.

1. Badge pill biru muda (`secondaryLight`) berikon centang-lencana: "100% Bebas Biaya & Sah Hukum" *(tinjau klaim — SAFETY_AND_LEGAL §5)*;
   judul biru tua besar **"Buat Surat Resmi Tanpa Pusing Format & Bahasa Hukum"**;
   subteks "Cukup isi formulir singkat 4 pertanyaan, surat langsung jadi dan siap dicetak." *(sesuai tangkapan terbaru; "4 pertanyaan" = 4 pertanyaan bernomor di Langkah 1; tidak ada fitur WhatsApp — K1/K2)*
2. **InfoBanner kuning** (ikon perisai-plus di lingkaran kuning): **"Hak Warga Negara yang Dijamin UU"** — "Negara mewajibkan bantuan hukum gratis bagi masyarakat pra-sejahtera lewat Pos Bantuan Hukum (Posbakum)."
3. **"Pilih Jenis Surat"** (ikon folder-bintang) + tautan kanan "Geser pilihan". **LetterTypeCard** disusun **vertikal** (pilih satu; yang terpilih berlatar `surfaceTint`, ikon putih di lingkaran biru tua, centang bulat biru tua; lainnya putih, ikon biru tua di lingkaran lavender, chevron ›):

| id | Ikon | Judul | Subjudul | Keterangan (hanya pada kartu terpilih) |
|---|---|---|---|---|
| `posbakum_request` *(default terpilih)* | palu hakim | Permohonan Pengacara Gratis (Posbakum) | Format resmi Pengadilan Negeri / LBH | Digunakan saat menghadapi panggilan polisi, gugatan sidang, atau sengketa dan tidak memiliki biaya pengacara. |
| `salary_phk_complaint` | tas kerja + tanda info | Pengaduan Pemotongan Gaji / PHK | Tujuan Pimpinan Perusahaan & Disnaker | *(tulis, gaya serupa)* |
| `loan_collection_rejection` | ponsel/dokumen bertanda silang | Penolakan Penagihan Ilegal Pinjol | Merujuk UU PDP & Aturan Resmi POJK | *(tulis)* |
| `family_power_of_attorney` | keluarga (orang tua & anak) | Surat Kuasa Dokumen Keluarga | Format sah bermeterai untuk urusan sipil | *(tulis)* |
| `bipartite_invitation` | Jabat tangan dalam lingkaran lavender (`surfaceTint2`) dengan ikon biru tua; gaya kartu, chevron, dan centang sama seperti jenis lain | Surat Undangan Perundingan (Bipartit) | Ajak pihak terkait berunding lebih dulu | Gunakan sebagai langkah pertama untuk mengajak pihak lain berunding secara damai sebelum menempuh jalur lain, misalnya perusahaan, pemilik tanah, atau pihak yang berselisih dengan Anda. Cocok saat masalahnya masih bisa dibicarakan. |

4. **Kartu langkah** (lavender `surfaceTint2`): "Langkah 1 dari 4" (biru tua, tebal) · "25% Selesai" (abu, kanan); progress bar biru tua (¼) di atas trek lavender; judul **"Data Diri & Cerita Masalah"**; kalimat bantuan abu: "Jangan panik, ceritakan dengan tenang agar kami bisa membantu Anda!" *(menggantikan kalimat mikrofon lama — K7)*
5. **Formulir langkah 1** (label bernomor tebal, wajib bertanda `*` merah; field putih rounded tanpa bingkai tegas, ikon abu di kanan):
   1. **Nama Lengkap (Sesuai KTP)** * — ikon orang; contoh isi "Siti Rahmawati"
   2. **Nomor WhatsApp / HP yang Aktif** * — ikon telepon; contoh "085712349876"
   3. **Ceritakan Masalah Anda Secara Singkat** * — multiline; contoh: "Saya pedagang kaki lima di pasar kemis. Kemarin barang dagangan disita tanpa surat tugas resmi dan diminta tebusan 2 juta rupiah oleh oknum. Saya butuh bantuan" *(Tanpa ikon mikrofon dan tanpa input suara — keputusan K7.)*
   4. **Apakah Anda memiliki SKTM dari Kelurahan?** — helper "Syarat wajib agar Posbakum Pengadilan membebaskan seluruh biaya jasa advokat." *(verifikasi klaim)* — radio kartu:
      "Sudah Punya SKTM" (ikon centang-lingkaran biru; terpilih, latar `surfaceTint`) · "Belum Punya / Baru Mau Buat" (ikon titik-tiga dalam lingkaran) · "Bantu Saya Buat Surat Pengantar RT/RW" (ikon tanda tanya kuning-olive). Radio bulat di kanan tiap kartu.
      *(Pertanyaan SKTM hanya relevan untuk `posbakum_request`; tipe surat lain memakai field khusus masing-masing — lihat bawah.)*
6. **Kartu "Panduan Mengurus SKTM di Kelurahan"** (latar `surfaceTint`; ikon buku putih di lingkaran biru tua; tiap langkah dalam kartu putih dengan nomor di lingkaran biru tua berangka putih; "Gratis tanpa dipungut biaya retribusi apa pun." *(verifikasi klaim)*), 3 langkah bernomor:
   1. **Surat Pengantar RT & RW** — Bawa fotokopi KTP & Kartu Keluarga ke Ketua RT/RW setempat minta tanda tangan pengantar tidak mampu.
   2. **Bawa ke Kantor Kelurahan** — Serahkan ke loket Pelayanan Terpadu. Petugas memeriksa dan mencetak lembar resmi SKTM berstempel dinas.
   3. **Lampirkan Bersama Surat Ini** — Serahkan ke petugas Posbakum di Pengadilan Negeri setempat untuk mendapatkan kuasa hukum gratis.
   Pada tangkapan layar kartu ini tampil walau "Sudah Punya SKTM" terpilih → tampilkan selalu (boleh dibuat bisa dilipat).
7. **"Pratinjau Draf Surat Otomatis"** (judul seksi, tanpa ikon) — kartu kertas putih berbayang berfont **monospace/mesin tik**, terisi realtime; label "Nama:", "No. HP:", "Status Ekonomi:" sans-serif tebal, nilainya monospace:
   - Judul tengah tebal: `SURAT PERMOHONAN BANTUAN HUKUM CUMA-CUMA`
   - Kanan: `Jakarta, 24 Mei 2024` *(kota & tanggal harus dinamis: tanggal hari ini; kota dari input — lihat Asumsi)*
   - `Kepada Yth. / Ketua Pos Bantuan Hukum (Posbakum) / Pengadilan Negeri Setempat`
   - `Saya yang bertanda tangan di bawah ini:` → **Nama:** …, **No. HP:** …, **Status Ekonomi:** "Berpenghasilan Tidak Tetap (Melampirkan SKTM)"
   - Isi: "Dengan ini memohon penunjukan advokat pendampingan secara cuma-cuma demi terwujudnya keadilan yang seadil-adilnya…"
   - Footer kartu: kiri miring biru "Format baku UU No. 16 Tahun 2011"; kanan badge lavender tebal "Tinggal Tanda Tangan".
   - **Tambahan wajib (tidak ada di tangkapan layar):** catatan kecil disclaimer surat (`SAFETY_AND_LEGAL.md` §2) di bawah kartu pratinjau dan di kaki PDF.
8. Tombol biru tua lebar: **"Lanjutkan & Lihat Surat Siap Unduh →"** *(satu-satunya CTA utama; tidak ada tombol "Kirim via WhatsApp" atau tombol bagikan lain)*; di bawahnya baris `surfaceTint` ber-ikon headset: **"Butuh Bantuan Mengisi? Hubungi Pendamping LBH"**.

**Field khusus per jenis surat (asumsi desain — mockup hanya menampilkan Posbakum):**

| Tipe | Field khusus (pertanyaan 4 di Langkah 1 untuk Posbakum; sisanya di Langkah 2) |
|---|---|
| `posbakum_request` | SKTM (radio) |
| `salary_phk_complaint` | Nama perusahaan, jabatan, lama bekerja, jenis masalah (potong gaji/PHK), tanggal kejadian |
| `loan_collection_rejection` | Nama aplikasi/penagih, tanggal penagihan, bentuk teror (pilih banyak) |
| `family_power_of_attorney` | Nama pemberi & penerima kuasa, urusan, hubungan keluarga, **Rincian dan batas kuasa** (wajib, teks multi-baris): tulis apa yang boleh dan tidak boleh dilakukan penerima kuasa. Ingatkan bahwa beberapa urusan bisa mensyaratkan bentuk kuasa tertentu; tanyakan ke instansi tujuan. |
| `bipartite_invitation` | **Nama pihak yang diundang** (wajib), jabatan atau hubungan dengan pembuat surat (opsional), usulan waktu dan tempat pertemuan, **Pokok bahasan perundingan** (teks multi-baris), **Hasil yang diharapkan** (teks multi-baris). `prefill.invitedPartyName`/`recipientName` mengisi nama pihak; `prefill.invitedPartyRole`/`recipientRole` mengisi jabatan atau hubungan; `prefill.meetingDate`/`meetingTime` dan `meetingPlace` mengisi usulan pertemuan; `prefill.topic`/`discussionPoints`/`story` mengisi Pokok bahasan; `prefill.desiredOutcome`/`purpose` mengisi Hasil yang diharapkan. Untuk tawaran Tanya AI pada kasus PHK, nama awal pihak yang diundang adalah “Pimpinan perusahaan” dan dapat diubah pengguna. |

Surat Bipartit juga tersedia sebagai kartu kelima di daftar "Pilih Jenis Surat". Jika dipilih langsung tanpa `prefill`, semua field khusus tetap kosong untuk diisi pengguna. Template umum memakai nama pihak yang diundang dan tidak mengasumsikan perusahaan atau PHK; nilai field mengisi sapaan, rincian pertemuan, pokok bahasan, dan hasil yang diharapkan di pratinjau/PDF.

**Langkah 2-4 (asumsi A2 - belum ada tangkapan layar):** *Langkah 2: Detail tambahan* (field khusus jenis surat di tabel atas, kota/alamat) - *Langkah 3: Periksa & edit surat* (draf lengkap bisa diedit; `[ISI: ...]` disorot) - *Langkah 4: Unduh, Cetak & Bagikan* (PDF A4; tiga aksi **Unduh PDF**, **Cetak**, dan **Bagikan**; catatan "Tinggal tanda tangan"; **tanpa** kirim WhatsApp). Unduh menyimpan satu file ke Downloads lewat MediaStore tanpa izin pada Android 10+, dan lewat SAF (`ACTION_CREATE_DOCUMENT`) pada Android 9 ke bawah agar tidak meminta izin; pengguna memilih Downloads di pemilih sistem. Nama file `Pranata_<jenis-surat>_<yyyyMMdd-HHmm>.pdf`; bila nama sudah dipakai, penyimpanan membuat nama unik tanpa menimpa file lama. Bagikan membuka menu berbagi sistem tanpa membuat salinan tersembunyi. Setelah unduh berhasil, tampilkan konfirmasi lokasi lalu kartu sukses **Surat berhasil diunduh** (atau teks lokasi yang dipilih untuk SAF), dengan aksi **Selesai** dan **Buat Surat Lagi**. Setelah `Printing.layoutPdf` mengembalikan `true`, tampilkan kartu sukses **Surat dikirim ke printer** dengan aksi yang sama. Tombol Unduh, Cetak, dan Bagikan tetap tersedia. Batal atau gagal hanya menampilkan pesan; jangan reset atau menghapus draf. Tidak ada reset otomatis setelah cetak. **Buat Surat Lagi** menghapus draf aktif dan mereset form ke daftar jenis dengan Posbakum terpilih serta semua isian dan `prefill` kosong. **Selesai** melakukan reset yang sama lalu membuka tab Beranda. Kedua reset membawa scroll ke atas. Draf yang belum selesai tetap autosaved dan dipulihkan saat kembali ke tab Buat Surat. Progres: 25% -> 50% -> 75% -> 100%.

**Perilaku:** pratinjau realtime (debounce ~300 ms); autosave draf lokal; validasi nama (≥3 huruf) & nomor (+62/08, 9–14 digit); AI hanya merapikan paragraf cerita dan menyarankan "Status Ekonomi" (lihat `AI_PROMPTS.md` §5) — pengguna bisa mengubahnya.
**State:** validasi gagal, draf tersimpan, AI gagal (pakai teks mentah pengguna), gagal membuat PDF.

---

## 5. Pelengkap

- `/cases/:id` Detail Kasus (lihat §1) — belum didesain.
- `/profile` Profil (dibuka dari avatar di header): nama & email akun, riwayat (chat, dokumen, surat), **Keluar** (`signOut`), **Hapus akun & semua data** (konfirmasi dua langkah), ukuran teks, tentang & disclaimer, kebijakan privasi. Belum didesain; buat minimal & sesuai gaya.
- Ganti Kata Sandi: lihat §0A.D (dirancang minimal). Pemulihan kata sandi lewat email: ditunda.
- Kontak LBH/Posbakum: tombol "Hubungi Pendamping LBH" membuka daftar kontak terverifikasi (`contacts.json`). Tautan WhatsApp hanya untuk menghubungi LBH bila ada nomor resmi — ini **bukan** fitur mengirim surat.
