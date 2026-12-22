# Laporan QA

Dijalankan 2026-12-22T19:06+07:00. Pemeriksaan: 149; lulus: 149; gagal: 0.

Metode: katalog & ID; keberadaan setiap file yang dirujuk; teks tampil tanpa label draf/penanda sumber/"Anda"; semua gambar dibuka
(Pillow verify); audio: sha256 MP3 = meta, profil suara sesuai, timestamp kata di dalam durasi audio, skrip & teks lisan ada;
video: ffprobe (H.264/AAC, 720×1280), decode penuh `ffmpeg -f null` tanpa error, durasi = metadata, subtitle urut & di dalam
durasi, sinkron narasi diukur dengan korelasi silang audio MP4 vs WAV master (toleransi ±40 ms), kuis valid; kebersihan: tanpa
absolute path, file kosong, placeholder, main.dart; sintaks Dart (tree-sitter); `git apply --check` patch pada commit be4390d.

Tidak dapat dijalankan di sini: `flutter analyze`, `flutter test`, `flutter build apk` (tidak ada Flutter SDK).

## Hasil

| Pemeriksaan | Hasil | Keterangan |
|---|---|---|
| 28 artikel kanonik di katalog | LULUS | 28 |
| 20 topik video di katalog | LULUS | 20 |
| ID artikel unik | LULUS |  |
| ID video unik | LULUS |  |
| Artikel BLOCKED tetap C07/C08/C09/C12 | LULUS | ART-C07,ART-C08,ART-C09,ART-C12 |
| Video BLOCKED tetap C05/C06/C07/C09 | LULUS | VTOP-C05,VTOP-C06,VTOP-C07,VTOP-C09 |
| ART-B10 hanya untuk peserta Mode Penelitian | LULUS |  |
| ART-X03 termasuk 28 kanonik (bukan ke-29) | LULUS |  |
| ART-B01 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B02 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B03 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B04 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B05 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B06 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B07 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B08 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B09 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B10 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B12 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B13 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B14 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-B15 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-C01 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-C02 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-C03 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-C04 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-C05 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-C07 tanpa file konten (blocked) | LULUS |  |
| ART-C08 tanpa file konten (blocked) | LULUS |  |
| ART-C09 tanpa file konten (blocked) | LULUS |  |
| ART-C10 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-C11 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-C12 tanpa file konten (blocked) | LULUS |  |
| ART-C13 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-C14 internal_review tidak ikut di aset aplikasi | LULUS |  |
| ART-X03 internal_review tidak ikut di aset aplikasi | LULUS |  |
| Semua file artikel, gambar, thumbnail ada | LULUS |  |
| Teks yang tampil tanpa label draf / penanda sumber / "Anda" | LULUS |  |
| Semua ilustrasi/thumbnail/poster dapat dibuka | LULUS |  |
| Audio ART-B07: MP3 cocok meta, profil BUMILIY-VOICE-ARTICLE-C, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-ARTICLE-C, durasi 158.59s, kata terakhir 158.30s |
| Audio GREET-PAGI: MP3 cocok meta, profil BUMILIY-VOICE-ARTICLE-C, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-ARTICLE-C, durasi 1.87s, kata terakhir 1.58s |
| Audio GREET-SIANG: MP3 cocok meta, profil BUMILIY-VOICE-ARTICLE-C, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-ARTICLE-C, durasi 1.70s, kata terakhir 1.46s |
| Audio GREET-SORE: MP3 cocok meta, profil BUMILIY-VOICE-ARTICLE-C, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-ARTICLE-C, durasi 1.78s, kata terakhir 1.50s |
| Audio GREET-MALAM: MP3 cocok meta, profil BUMILIY-VOICE-ARTICLE-C, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-ARTICLE-C, durasi 1.54s, kata terakhir 1.28s |
| Video VTOP-B01: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 35.21s, meta 35.21s |
| Video VTOP-B01: subtitle 10 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-B01: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-B01: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-B01: profil suara VIDEO-B | LULUS |  |
| Video VTOP-B02: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 40.50s, meta 40.49s |
| Video VTOP-B02: subtitle 10 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-B02: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-B02: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-B02: profil suara VIDEO-B | LULUS |  |
| Video VTOP-B03: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 38.50s, meta 38.52s |
| Video VTOP-B03: subtitle 10 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-B03: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-B03: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-B03: profil suara VIDEO-B | LULUS |  |
| Video VTOP-B04: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 39.00s, meta 39.01s |
| Video VTOP-B04: subtitle 10 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-B04: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-B04: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-B04: profil suara VIDEO-B | LULUS |  |
| Video VTOP-B05: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 41.50s, meta 41.52s |
| Video VTOP-B05: subtitle 11 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-B05: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-B05: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-B05: profil suara VIDEO-B | LULUS |  |
| Video VTOP-B06: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 36.67s, meta 36.66s |
| Video VTOP-B06: subtitle 9 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-B06: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-B06: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-B06: profil suara VIDEO-B | LULUS |  |
| Video VTOP-B07: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 43.88s, meta 43.88s |
| Video VTOP-B07: subtitle 11 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-B07: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-B07: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-B07: profil suara VIDEO-B | LULUS |  |
| Video VTOP-B08: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 39.04s, meta 39.05s |
| Video VTOP-B08: subtitle 10 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-B08: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-B08: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-B08: profil suara VIDEO-B | LULUS |  |
| Video VTOP-B09: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 34.83s, meta 34.82s |
| Video VTOP-B09: subtitle 10 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-B09: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-B09: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-B09: profil suara VIDEO-B | LULUS |  |
| Video VTOP-B10: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 35.71s, meta 35.69s |
| Video VTOP-B10: subtitle 9 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-B10: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-B10: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-B10: profil suara VIDEO-B | LULUS |  |
| Video VTOP-C01: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 61.83s, meta 61.82s |
| Video VTOP-C01: subtitle 17 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-C01: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-C01: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-C01: profil suara VIDEO-B | LULUS |  |
| Video VTOP-C02: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 37.29s, meta 37.30s |
| Video VTOP-C02: subtitle 10 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-C02: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-C02: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-C02: profil suara VIDEO-B | LULUS |  |
| Video VTOP-C03: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 45.50s, meta 45.49s |
| Video VTOP-C03: subtitle 11 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-C03: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-C03: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-C03: profil suara VIDEO-B | LULUS |  |
| Video VTOP-C04: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 33.25s, meta 33.25s |
| Video VTOP-C04: subtitle 10 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-C04: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-C04: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-C04: profil suara VIDEO-B | LULUS |  |
| Video VTOP-C08: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 36.58s, meta 36.57s |
| Video VTOP-C08: subtitle 10 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-C08: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-C08: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-C08: profil suara VIDEO-B | LULUS |  |
| Video VTOP-C10: H.264+AAC, 720x1280, durasi cocok metadata, decode penuh tanpa error | LULUS | video 34.17s, meta 34.18s |
| Video VTOP-C10: subtitle 10 cue berurutan dan di dalam durasi | LULUS |  |
| Video VTOP-C10: narasi sinkron (lag 0 ms) | LULUS |  |
| Video VTOP-C10: 2 kuis valid, jawaban benar ada di opsi, waktu urut | LULUS |  |
| Video VTOP-C10: profil suara VIDEO-B | LULUS |  |
| Audio VTOP-B01: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 30.84s, kata terakhir 30.60s |
| Audio VTOP-B02: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 36.12s, kata terakhir 36.00s |
| Audio VTOP-B03: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 34.15s, kata terakhir 33.88s |
| Audio VTOP-B04: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 34.66s, kata terakhir 34.38s |
| Audio VTOP-B05: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 37.15s, kata terakhir 37.02s |
| Audio VTOP-B06: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 32.30s, kata terakhir 32.06s |
| Audio VTOP-B07: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 39.50s, kata terakhir 39.30s |
| Audio VTOP-B08: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 34.68s, kata terakhir 34.44s |
| Audio VTOP-B09: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 30.46s, kata terakhir 30.22s |
| Audio VTOP-B10: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 31.32s, kata terakhir 31.12s |
| Audio VTOP-C01: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 57.46s, kata terakhir 57.46s |
| Audio VTOP-C02: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 32.93s, kata terakhir 32.76s |
| Audio VTOP-C03: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 41.14s, kata terakhir 40.94s |
| Audio VTOP-C04: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 28.90s, kata terakhir 28.68s |
| Audio VTOP-C08: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 32.21s, kata terakhir 31.96s |
| Audio VTOP-C10: MP3 cocok meta, profil BUMILIY-VOICE-VIDEO-B, timestamp dalam durasi, skrip+teks lisan+label AI ada | LULUS | profil BUMILIY-VOICE-VIDEO-B, durasi 29.81s, kata terakhir 29.60s |
| Narasi video tersedia untuk 16 VTOP | LULUS |  |
| Tidak ada absolute path di file teks | LULUS |  |
| Tidak ada file kosong | LULUS |  |
| Tidak ada placeholder di aset aplikasi | LULUS |  |
| Tidak ada main.dart / kode anggota tim lain di ZIP | LULUS |  |
| Cek sintaks Dart (tree-sitter) lib + test | LULUS | files 23 syntax errors 0 |
| Cek sintaks Dart contoh integrasi | LULUS | files 2 syntax errors 0 |
| integration_patch.diff dapat diterapkan pada commit be4390d (git apply --check) | LULUS |  |
| Semua folder aset di pubspec.yaml ada dan berisi file | LULUS | 26 folder |

## Audio

| ID | Profil | Durasi | Kata | WER Whisper |
|---|---|---|---|---|
| ART-B07 | BUMILIY-VOICE-ARTICLE-C | 158.59 s | 385 | 0.023 |
| GREET-PAGI | BUMILIY-VOICE-ARTICLE-C | 1.87 s | 3 | 0.0 |
| GREET-SIANG | BUMILIY-VOICE-ARTICLE-C | 1.70 s | 3 | 0.0 |
| GREET-SORE | BUMILIY-VOICE-ARTICLE-C | 1.78 s | 3 | 0.0 |
| GREET-MALAM | BUMILIY-VOICE-ARTICLE-C | 1.54 s | 3 | 0.0 |
| VTOP-B01 | BUMILIY-VOICE-VIDEO-B | 30.84 s | 68 | 0.014 |
| VTOP-B02 | BUMILIY-VOICE-VIDEO-B | 36.12 s | 81 | 0.0 |
| VTOP-B03 | BUMILIY-VOICE-VIDEO-B | 34.15 s | 71 | 0.014 |
| VTOP-B04 | BUMILIY-VOICE-VIDEO-B | 34.66 s | 76 | 0.026 |
| VTOP-B05 | BUMILIY-VOICE-VIDEO-B | 37.15 s | 82 | 0.012 |
| VTOP-B06 | BUMILIY-VOICE-VIDEO-B | 32.30 s | 65 | 0.082 |
| VTOP-B07 | BUMILIY-VOICE-VIDEO-B | 39.50 s | 79 | 0.013 |
| VTOP-B08 | BUMILIY-VOICE-VIDEO-B | 34.68 s | 71 | 0.0 |
| VTOP-B09 | BUMILIY-VOICE-VIDEO-B | 30.46 s | 61 | 0.033 |
| VTOP-B10 | BUMILIY-VOICE-VIDEO-B | 31.32 s | 65 | 0.015 |
| VTOP-C01 | BUMILIY-VOICE-VIDEO-B | 57.46 s | 120 | 0.0 |
| VTOP-C02 | BUMILIY-VOICE-VIDEO-B | 32.93 s | 74 | 0.0 |
| VTOP-C03 | BUMILIY-VOICE-VIDEO-B | 41.14 s | 90 | 0.065 |
| VTOP-C04 | BUMILIY-VOICE-VIDEO-B | 28.90 s | 64 | 0.0 |
| VTOP-C08 | BUMILIY-VOICE-VIDEO-B | 32.21 s | 62 | 0.0 |
| VTOP-C10 | BUMILIY-VOICE-VIDEO-B | 29.81 s | 64 | 0.0 |
