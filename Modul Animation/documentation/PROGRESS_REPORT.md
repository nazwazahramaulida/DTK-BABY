# Laporan progres

Diperbarui 2026-12-22T17:35+07:00.

## Video tersedia di paket (3 dari 16)

- VTOP-B01 — Perjalanan Bilirubin: Dari Sel Darah Merah hingga Keluar dari Tubuh (35.2 s)
- VTOP-B02 — Kapan Bayi Kuning Perlu Diperiksa? (40.5 s)
- VTOP-B03 — Penyebab dan Faktor Risiko Bayi Kuning (38.5 s)

## Video belum selesai dirender (13)

- VTOP-B04 — Menyusu, Asupan, dan Popok Bayi: status RENDERING, belum ada file; disembunyikan di aplikasi
- VTOP-B05 — Mengenali Tanda Bahaya pada Bayi Kuning: status RENDERING, belum ada file; disembunyikan di aplikasi
- VTOP-B06 — Bagaimana TcB dan TSB Memeriksa Bilirubin?: status RENDERING, belum ada file; disembunyikan di aplikasi
- VTOP-B07 — Skrining Kamera Smartphone: Dua Foto, Satu Batas Penting: status RENDERING, belum ada file; disembunyikan di aplikasi
- VTOP-B08 — Memahami Rapor dan Menyiapkan Kontrol: status RENDERING, belum ada file; disembunyikan di aplikasi
- VTOP-B09 — Mengenal Fototerapi: status RENDERING, belum ada file; disembunyikan di aplikasi
- VTOP-B10 — Merawat Bayi di Rumah: Pemantauan dan Mitos: status RENDERING, belum ada file; disembunyikan di aplikasi
- VTOP-C01 — Mengenal Bibir Sumbing dan Jenis-Jenis Celah: status RENDERING, belum ada file; disembunyikan di aplikasi
- VTOP-C02 — Penyebab dan Faktor Risiko Celah Bibir dan Langit-Langit: status RENDERING, belum ada file; disembunyikan di aplikasi
- VTOP-C03 — Mengapa Menyusu Dapat Lebih Menantang?: status RENDERING, belum ada file; disembunyikan di aplikasi
- VTOP-C04 — Alat Bantu Minum, Posisi, dan Pemantauan Pertumbuhan: status RENDERING, belum ada file; disembunyikan di aplikasi
- VTOP-C08 — Perjalanan Evaluasi dan Operasi: status RENDERING, belum ada file; disembunyikan di aplikasi
- VTOP-C10 — Perawatan Jangka Panjang dan Dukungan Keluarga: status RENDERING, belum ada file; disembunyikan di aplikasi

## Ditahan (protocol-gated, bukan bagian render)

- VTOP-C05, VTOP-C06, VTOP-C07, VTOP-C09; ART-C07, ART-C08, ART-C09, ART-C12

## Menambahkan video yang baru selesai

Salin `<ID>.mp4`, `<ID>.vtt`, `<ID>.poster.jpg`, `<ID>.video.json` ke `flutter_package/assets/education/videos/<ID>/`,
tambahkan `- assets/education/videos/<ID>/` di `pubspec.yaml`, lalu ubah `availability` video itu di katalog menjadi `available`
dengan `meta_file` dan `poster` yang sesuai. Untuk paket ini langkah tersebut dijalankan ulang oleh skrip perakitan beserta QA, manifest, dan checksum.
