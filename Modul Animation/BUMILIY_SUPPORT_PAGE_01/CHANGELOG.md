# Changelog

## 0.9.0 — 22 Desember 2026 (FINAL untuk serah terima PIC)

### Ditambahkan
- Paket Flutter lokal `bumiliy_education`: Education Center (Bilirubin; Celah Bibir & Langit-langit), halaman artikel editorial,
  narasi dengan sapaan sesuai jam dan sorotan per kata, pemutar video dengan subtitle WebVTT, kuis overlay di checkpoint
  (video, audio, subtitle berhenti bersamaan; 2/1/0 bintang), timeline 24 jam, peta tubuh interaktif, glosarium, sumber,
  checklist, progres lokal, adaptor tema/navigasi/flag Mode Penelitian, 3 file test.
- 16 video animasi 3D MP4 (VTOP-B01–B10, C01, C02, C03, C04, C08, C10) dengan narasi profil VIDEO-B, musik latar lembut,
  kartu judul, kartu teks per shot, label dengan garis penunjuk, transisi dissolve, kartu keselamatan penutup,
  subtitle WebVTT/SRT (juga tertanam sebagai trek mov_text), poster, dan metadata shot + kuis per video.
- Katalog runtime: 28 artikel kanonik dan 20 topik video dengan status ketersediaan (available / research_only / blocked).
- Patch integrasi minimal, contoh route/entrypoint, dokumentasi, register aset, manifest, checksum.

### Diubah (keputusan PIC 22 Desember)
- 5A: isi VTOP-C02 dan VTOP-C03 ditukar sesuai judul katalog (storyboard, narasi, subtitle, audio, video); bagian jenis
  celah digabung ke VTOP-C01 (judul "…dan Jenis-Jenis Celah"); kuis tetap dari katalog dengan posisi menyesuaikan shot.
- 5B: VTOP-C08 paragraf 3 memakai "operasi perbaikan bibir" dan "operasi perbaikan langit-langit".
- 5C: Mode Penelitian dipisah dari mode keluarga (ART-B09, ART-B10, ART-B12); ART-B10 hanya tampil bagi peserta riset.
- 5D: telapak tangan/kaki tetap di ART-B07; "tidak tampak kuning belum berarti pasti aman" di ART-B03/B06/B15.
- 5E: "Bunda" konsisten; ART-B07 paragraf 10 disintesis ulang.
- Halaman pengguna tidak lagi menampilkan label draf; status review hanya di metadata internal.

### Tidak berubah
- Profil suara v6, tempo, cfg, timesteps, seed. 23 draf artikel dipertahankan (hanya bagian terdampak yang disunting).
- ID artikel dan video; item BLOCKED (ART-C07/C08/C09/C12, VTOP-C05/C06/C07/C09).

### Catatan
- Durasi video mengikuti narasi yang disetujui (±30–60 detik), bukan estimasi 3–4 menit di storyboard.
- Build Flutter belum dijalankan di lingkungan pembuatan (tidak ada SDK); status INTEGRATED = false.
