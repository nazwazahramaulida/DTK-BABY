# Dependency

## Paket Flutter `bumiliy_education`

| Paket | Versi | Lisensi | Fungsi |
|---|---|---|---|
| flutter (SDK) | ≥ 3.47.0 (CI tim: 3.47.9) | BSD-3-Clause | UI |
| `video_player` | ^2.14.1 | BSD-3-Clause | Memutar MP4 dari aset paket + subtitle WebVTT |
| `audioplayers` | ^6.8.1 | MIT | Memutar MP3 narasi & sapaan dari aset paket |
| `shared_preferences` | ^2.5.6 (sama dengan host) | BSD-3-Clause | Progres lokal (dibaca, bintang kuis, checklist) |
| `flutter_test` (dev) | SDK | BSD-3-Clause | Test |

Versi `video_player` dan `audioplayers` diambil dari pub.dev (versi stabil terbaru saat dicek). Paket tidak menambah
dependency ke aplikasi selain tiga di atas, tidak memakai `google_fonts`, dan tidak mengubah versi dependency host.
Font yang dipakai adalah font tema aplikasi (Nunito via tema host).

## Alat produksi (tidak dibundel di aplikasi)

| Alat | Lisensi | Fungsi |
|---|---|---|
| VoxCPM2 (openbmb) | Apache-2.0 | Sintesis narasi |
| wav2vec2-large-xlsr-indonesian | Apache-2.0 | Forced alignment (timestamp kata) |
| Whisper large-v3-turbo | MIT | QA transkripsi |
| ECAPA (SpeechBrain) | Apache-2.0 | QA drift suara |
| moderngl, numpy, scipy, scikit-image, OpenCV, Pillow, cairocffi | MIT/BSD/Apache | Render animasi 3D |
| FFmpeg (libx264, AAC) | LGPL/GPL (alat build, bukan bagian aplikasi) | Encode MP4 |
| Nunito | SIL OFL 1.1 | Teks di video |
