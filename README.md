# Pranata

Asisten informasi hukum digital dengan bahasa yang ramah dan terbuka. Aplikasi
ini memberi informasi awal dan tidak menggantikan advokat.

## Menjalankan mode mock

Tidak perlu kunci atau konfigurasi backend untuk menjalankan kerangka dasar:

```sh
flutter run --dart-define-from-file=env/example.json
```

`env/example.json` memakai `USE_MOCK: true` dan hanya berisi nilai contoh.
Jangan menaruh kunci Gemini atau Supabase rahasia di aplikasi atau Git. Konfigurasi
lokal `env/dev.json` diabaikan oleh Git.

## Pemeriksaan

```sh
flutter analyze
flutter test
```

## Pemeriksaan secret sebelum commit

Hook lokal memakai Dart SDK dan memeriksa baris baru di staging area. Aktifkan
sekali dari root repo:

```sh
git config core.hooksPath .githooks
```
