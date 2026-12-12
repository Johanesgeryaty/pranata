# DESIGN SYSTEM — Pranata

Sumber: tangkapan layar aplikasi di `docs/design/app/` (utama) dan `docs/design/mockup-awal/`. Nilai warna di bawah **diambil (sampling piksel) dari tangkapan `app/`** (putaran 4) → bersifat perkiraan.
Jika tim punya file Figma/token asli, **file itu menang** — perbarui tabel ini.
Implementasikan sebagai `ThemeData` + `ThemeExtension` (`lib/core/theme/`). Jangan hardcode warna di widget.

## 1. Karakter visual

Tenang, tepercaya, hangat. Biru tua institusional + kuning hangat sebagai aksen ramah. Banyak ruang putih,
kartu membulat, ikon garis sederhana. Kesan "pendamping", bukan "kantor pengadilan".

## 2. Warna (token)

| Token | Hex (≈) | Pemakaian |
|-------|---------|-----------|
| `primary` | `#00457B` | Tombol utama, teks judul penting, ikon avatar, tab aktif, lingkaran nomor panduan SKTM |
| `primaryContainerGradientStart/End` | `#02477D` → `#026491` | Banner hero Beranda (gradasi diagonal, kiri-atas → kanan-bawah) |
| `secondaryLight` | `#C8E6FF` | Badge pill atas ("Pemeriksa Dokumen Terbuka", "100% Bebas Biaya…"), kotak ikon "Cek & Foto Surat" |
| `iconBlueSoft` | `#D3E4FF` | Lingkaran ikon kartu kasus biru, lingkaran nomor (langkah chat, accordion) |
| `userBubble` | `#7CC9FD` | Gelembung chat pengguna |
| `accentYellow` | `#FFE082` | Kotak ikon "Bikin Surat Laporan", ikon kartu Ketenagakerjaan, kotak "Bantuan Langsung Tanpa Ribet" |
| `warningContainer` | `#FCEFCD` | Kartu "Hak Warga Negara yang Dijamin UU" |
| `surface` / `background` | `#FAF8FF` | Latar layar app (putih kebiruan sangat muda) |
| `surfaceCard` | `#FFFFFF` | Kartu |
| `surfaceTint` | `#F2F3FF` | PersonaHeader, kotak sambutan AI, UploadPanel, kartu jenis surat terpilih, kartu langkah/panduan SKTM |
| `surfaceTint2` | `#EAEDFF` | Chip filter tidak aktif, chip dasar hukum, kartu Pendampingan Warga, kotak disclaimer Beranda, Catatan Transparansi, tombol sekunder "Pilih dari Galeri…", accordion netral |
| `textPrimary` | `#131B2E` (navy sangat gelap) | Teks utama |
| `textSecondary` | `#424750` | Deskripsi, teks chip tidak aktif |
| `dangerContainer` / `danger` / `onDangerContainer` | `#FFDAD6` / `#BA1A1A` / `#93000A` | Indikator 🔴; label "Ancaman Pinjol Ilegal"; ikon kasus pinjol |
| `cautionContainer` / `caution` / `onCautionContainer` | `#FFE082` / `#725C00` / `#564500` | Indikator 🟡; label "Ketenagakerjaan" |
| `cautionSoft` | `#F5E7BB` | Accordion "Rekomendasi Tindakan Kami" |
| `safeContainer` / `safe` | `#E2E7FF` / `#00457B` | Indikator 🔵 aman (lavender kebiruan, bukan hijau); chip pertanyaan lanjutan Tanya AI |
| `authField` | `#FCFCFC` (bingkai abu muda, placeholder `#94A3B8`) | Field Login/Daftar |
| `authBackground` | `#FFFFFF` | Latar Onboarding/Login/Daftar |

**Nada kategori kasus (CaseCard):** ikon bulat + label berwarna — Agraria & Waris = biru muda/biru; Pinjol Ilegal = merah muda/merah tua;
Ketenagakerjaan = kuning/cokelat-olive; Penipuan Digital = biru muda/biru. Definisikan sebagai `CaseTone { blue, red, yellow }` → pasangan (iconBg, labelColor).

Aturan: status **bukan hanya warna** → selalu pasangkan ikon (`error`, `warning`, `verified`) + label teks.
Dukungan dark mode: opsional (Fase 6); token disiapkan sejak awal.

## 3. Tipografi

- Font terlihat seperti **Plus Jakarta Sans** (sans geometris humanis). Gunakan `google_fonts` atau bundel offline.
  Logo "PRANATA" memakai serif (aset logo, jangan diketik ulang — pakai file logo).
- **Pratinjau surat** memakai font **monospace/mesin tik** (mis. Courier Prime / Courier New) agar terasa seperti dokumen; label tebal ("Nama:", "No. HP:") tetap sans-serif tebal seperti di tangkapan layar.
- Skala (sp): Display/Hero 24–26 w700 · Judul layar 22 w700 · Judul kartu 16 w700 · Body 14–15 w400/500 ·
  Caption 12 w400.
- Line height ≥ 1,4 untuk body. Hormati `textScaleFactor` sistem hingga 1,3×.

## 4. Spacing, bentuk, elevasi

- Grid 4dp; padding layar horizontal 16–20dp; jarak antar kartu 12–16dp.
- Radius: kartu 16–20dp; tombol 14–16dp (tombol utama tinggi ≥ 56dp); chip pill (full); gelembung chat 20dp.
- Elevasi rendah (shadow lembut, 1–2); hero banner shadow sedikit lebih kuat.
- Safe area: hormati notch/dynamic island dan gesture bar.

## 5. Ikonografi

Ikon garis (outline), Material Symbols Rounded / Lucide. Ikon kunci: home, forum/chat, document_scanner, edit_document,
gavel, balance (timbangan keadilan watermark di hero), verified_user, lock, call_to_action, warning, error.

## 6. Komponen (buat sebagai widget reusable di `lib/core/widgets/`)

| Komponen | Deskripsi | Dipakai di |
|----------|-----------|-----------|
| `PranataAppBar` | Logo kiri (aset), avatar profil bulat `primary` kanan | Semua layar |
| `PranataBottomNav` | 4 item: Beranda, Tanya AI, Cek Surat, Buat Surat. Aktif: ikon+label `primary`, tidak aktif abu | Semua |
| `PillBadge` | Chip pill berikon + teks (mis. "Bantuan Hukum Terbuka & Ramah") | Hero, header layar |
| `HeroBanner` | Gradasi biru, badge, judul putih, subteks, watermark timbangan | Beranda |
| `ServiceCard` | Ikon dalam kotak warna, judul, deskripsi, panah ↗ | Beranda |
| `ServiceRowCard` | Variasi lebar: ikon, teks, CTA "Mulai →" | Beranda |
| `CompanionCard` | Latar `surfaceTint2`; foto persegi rounded kiri + teks pendampingan warga | Beranda |
| `CategoryChips` | Chip filter horizontal scroll; aktif = `primary` teks putih; tidak aktif = `surfaceTint2` teks `textSecondary` | Beranda |
| `CaseCard` | Ikon bulat berwarna kiri; label kategori berwarna + chip dasar hukum lavender `surfaceTint2` berteks abu gelap (kanan), judul tebal, ringkasan, "Baca Solusi ›" rata kanan | Beranda |
| `NoteCard` | Kartu putih: ikon "i" cokelat + judul + teks + kotak `surfaceTint2` berikon perisai berisi disclaimer | Beranda (akhir) |
| `BottomSheetPicker` | Latar putih, judul besar "Ambil Foto dari" (kiri), tombol ✕ (kanan), 3 opsi ikon berlabel sejajar (Galeri, Google Drive, File Saya) | Cek Surat |
| `AccordionTile` | Nomor dalam lingkaran + judul + chevron (bawah = tertutup, atas = terbuka); varian `neutral` (`surfaceTint2`) & `caution` (`cautionSoft`, ikon "!" di lingkaran olive menggantikan nomor); isi terbuka dapat memuat callout putih berikon | Cek Surat |
| `FollowUpChips` | Label berikon (teks biasa, tidak tebal) + chip pill `safeContainer` horizontal ber-ikon (help/clock), teks tebal | Tanya AI |
| `RadioCard` | Kartu putih (terpilih: `surfaceTint`) dengan ikon kiri, label tebal, radio bulat kanan | Buat Surat |
| `GuideCard` | Kartu `surfaceTint`: lingkaran ikon buku biru tua + judul + subjudul; 3 langkah dalam kartu putih masing-masing, nomor di lingkaran `primary` berangka putih | Buat Surat (panduan SKTM) |
| `PersonaHeader` | Avatar bot + "Sahabat Keadilan" + status "Bahasa Santun & Awam" + deskripsi | Tanya AI |
| `ChatBubbleUser` / `ChatBubbleAi` | Bubble biru (kanan) / kartu terang dengan langkah bernomor (kiri) | Tanya AI |
| `NumberedStep` | Lingkaran `iconBlueSoft` berangka + judul `primary` tebal + isi abu (mendukung tebal/miring) | Tanya AI |
| `LetterOfferBox` | Kotak kuning + tombol "Buat Surat … Sekarang" | Tanya AI |
| `FeedbackRow` | "Apakah penjelasan ini jelas?" + 2 tombol ikon jempol (atas/bawah) kecil berlatar lavender, sudut membulat | Tanya AI |
| `ChatInputBar` | Input teks + kirim + saran pertanyaan (chips) | Tanya AI |
| `UploadPanel` | Ikon scan, judul, tombol utama (kamera), tombol sekunder (galeri/PDF), catatan privasi | Cek Surat |
| `RecentDocTile` | Ikon dokumen, badge "Selesai Dianalisis", kategori, judul | Cek Surat |
| `RiskIndicatorCard` | Variasi `danger`/`caution`/`safe`: ikon bulat penuh kiri, judul tebal, penjelasan; kanan chevron › (danger/caution) atau ikon centang-lingkaran (safe) | Cek Surat |
| `KeyPointAccordion` | Menu lipat "3 hal pokok" | Cek Surat |
| `InfoBanner` (kuning) | Ikon perisai + judul + teks (hak warga/UU) | Buat Surat, Tanya AI |
| `LetterTypeCard` | Ikon dalam lingkaran (terpilih: lingkaran `primary` ikon putih; lainnya: lingkaran lavender ikon biru tua), judul, subjudul format, deskripsi penggunaan (hanya saat terpilih), centang bulat `primary` jika dipilih / chevron › jika tidak | Buat Surat |
| `StepProgress` | "Langkah 1 dari 4 · 25% Selesai" + bar + judul + kalimat bantuan | Buat Surat |
| `LabeledTextField` | Label bernomor, bintang wajib, ikon kanan, helper | Buat Surat |
| `LetterPreview` | Kartu putih, font mesin tik, judul tengah tebal, tanggal kanan; footer: teks miring biru ("Format baku UU No. 16 Tahun 2011") + badge "Tinggal Tanda Tangan"; terisi realtime | Buat Surat |
| `DisclaimerFooter` | Catatan kecil abu berisi disclaimer pendek/surat baku (tidak terlihat di tangkapan, tambahan wajib) | Jawaban AI, hasil Cek Surat, pratinjau surat (Beranda memakai `NoteCard`) |
| `OnboardingPage` + `PageDots` | Area ilustrasi, judul biru tua, deskripsi abu, 3 titik indikator (aktif `primary`, tidak aktif biru pucat), baris aksi "Lewati"/"Lanjut" | Onboarding |
| `AuthScaffold` | Latar putih, panah kembali, logo kecil, ilustrasi, judul 2 baris biru tua tebal | Login, Daftar |
| `AuthTextField` / `PasswordField` | Label di atas; field `authField` (putih keabuan) berbingkai tipis abu muda radius ±12, ikon kiri (amplop/gembok), placeholder abu; `PasswordField` + ikon mata-coret kanan | Login, Daftar |
| `OrDivider` | Garis titik-titik + teks "Atau" | Login, Daftar |
| `SocialAuthButton` | Satu tombol ikon: logo resmi Google (huruf "G" berwarna, tanpa latar) di tengah; area sentuh tetap ≥ 48dp | Login, Daftar |
| `AuthLink` | Teks biru tua tebal bergaris bawah halus ("Ganti Kata Sandi", "Daftar Sekarang!", "Masuk Akun!") | Login, Onboarding |

## 7. Pola interaksi

- Navigasi: bottom nav persisten, **state tiap tab dipertahankan** (`StatefulShellRoute`).
- Loading AI: skeleton/typing indicator, bukan spinner kosong. Batas waktu → pesan ramah + coba lagi.
- Error: bahasa manusia ("Maaf, koneksi terputus. Coba lagi ya."), bukan kode teknis.
- Konfirmasi sebelum menghapus data. Tidak ada dark pattern.
- Haptic ringan pada aksi utama (opsional).

## 8. Tone of voice (microcopy)

- Hangat & menenangkan: "Jangan panik ya, Anda tidak sendirian."
- Sapaan: "Anda" (sopan), sesekali "Pak/Bu" bila pengguna memakainya. Hindari "lu/gue", hindari bahasa kaku birokrasi.
- Kalimat pendek, kata kerja aktif, satu ide per kalimat.
- Jangan menakut-nakuti, jangan menjanjikan hasil ("pasti menang"). Gunakan "berpotensi", "umumnya", "sebaiknya".
- **Sapaan seragam "Anda"** di seluruh aplikasi termasuk onboarding (keputusan K8). Catatan visual yang belum diputuskan: label field Login abu gelap vs Daftar biru tua; field Nama tanpa ikon kiri. Tampilkan seperti tangkapan layar sampai diputuskan.
- Contoh label dari aplikasi (pakai persis): "Buat Akun", "Masuk", "Daftar Sekarang!", "Masuk Akun!", "Ingat Saya", "Ganti Kata Sandi", "Bikin Surat Laporan", "Cek & Foto Surat", "Tanya Hukum Santai",
  "Baca Solusi", "Ambil Foto Surat dengan Ponsel", "Pilih dari Galeri atau File PDF", "Pilih Jenis Surat",
  "Tanya Asisten AI Mengenai Surat Ini", "Lanjutkan & Lihat Surat Siap Unduh", "Butuh Bantuan Mengisi? Hubungi Pendamping LBH".
- Ejaan baku: placeholder chat di mockup tertulis "Tanyakan masalah Anda disini" (seharusnya "di sini"). Default tampilkan persis; ubah hanya setelah pemilik proyek setuju.
