# Produksi video animasi

## Cara video dibuat

Setiap VTOP adalah satu video edukasi utuh (bukan MP3 dengan gambar diam):

- **Timeline dari narasi final.** Batas tiap shot diambil dari segmen paragraf `meta.json` narasi yang disetujui; 1,4 detik
  kartu judul di awal, 3 detik kartu keselamatan di akhir.
- **Animasi 3D sinematik.** Render real-time headless (OpenGL 4.5 via EGL, llvmpipe) dengan MSAA 4×, shadow map 2048² PCF,
  depth of field, bloom, tone mapping ACES, vignette, grain.
- **Isi adegan.**
  - Karakter: ibu berhijab, perawat, dokter, peneliti, bayi bedong. Ekspresi, kedipan, gerak bicara, dan ibu menimang bayi.
  - Set ruangan rumah, klinik, ruang konsultasi, dan ruang bayi.
  - Model anatomi: pembuluh darah dengan sel darah merah, hati dan kantong empedu, sel hati, empedu–usus, molekul bilirubin
    dengan cahaya biru, wajah tanpa celah / celah unilateral / bilateral, langit-langit, potongan mulut, telinga, gigi, DNA.
  - Diagram 3D: timeline 0–72 jam, ikon tanda bahaya, alat bantu minum, rapor, meja dokumen, ponsel Mode Penelitian,
    koreksi pencahayaan, grafik ilustrasi.
- **Gerak kamera.** Orbit, dolly-in, crane ke atas meja, dan tracking di dalam pembuluh darah.
- **Overlay.** Kartu teks layar per shot (dari storyboard), label dengan garis penunjuk ke objek 3D, catatan "ilustrasi warna",
  dan transisi dissolve antar-shot.
- **Audio.** Narasi profil VIDEO-B ditambah musik latar instrumental lembut buatan kode. Musik ditekan (ducking) di bawah suara.
- **Subtitle.** WebVTT (dipakai aplikasi) dan SRT dari timestamp per kata. Cue tidak melewati batas shot, maksimal 2 baris
  × 38 karakter. Juga tertanam sebagai trek `mov_text`.
- **Kuis.** Tidak dibakar ke video. Aplikasi menampilkan overlay pada `quiz_checkpoints[].timestamp_ms` (akhir narasi shot
  checkpoint) lalu menjeda video, audio, dan subtitle bersamaan.
- **Format.** MP4 H.264 High (CRF 21, preset veryfast), AAC 128 kbps 48 kHz, 720×1280 (9:16), 24 fps, `faststart`.

Metadata per video (`assets/education/videos/<ID>/<ID>.video.json`): `video_topic_id`, `title`, `duration_ms`, `video_file`,
`poster_file`, `subtitle_file`, `narration_offset_ms`, `voice_profile`, `shots[]` (tujuan, waktu, teks layar, arahan visual, kamera,
transisi), `quiz_checkpoints[]` (quiz_id, after_shot, timestamp_ms, question, options, correct_option_id, explanation_correct,
feedback_incorrect, retry_policy, star_rule, resume_policy, source_ids).

Kode sumber lengkap ada di `content/videos/video_source/`: mesin render, pustaka adegan, rencana shot (`shots.py`), dan
penyusun film. Rencana shot memetakan setiap shot storyboard ke satu templat adegan. Label hanya mengulang kata dari narasi
atau teks layar.

## Referensi gaya

Tiga tautan YouTube referensi tidak dapat dibuka isinya dari lingkungan produksi (hanya metadata generik / rate limit), jadi
gaya mengikuti definisi "3D cinematic" di MASTER_PROMPT v2.2 §12.2. Batasannya: animasi prosedural bergaya ilustratif
(karakter stylized, bukan fotorealistik) yang dirender di CPU.

## Daftar video

| ID | Durasi | Ukuran | Shot | Cue subtitle | Kuis (ms) | Sinkron narasi |
|---|---|---|---|---|---|---|
| VTOP-B01 | 35.2 s | 5.9 MB | 5 | 10 | 11340, 22990 | +0 ms |
| VTOP-B02 | 40.5 s | 6.4 MB | 5 | 10 | 17330, 29530 | +0 ms |
| VTOP-B03 | 38.5 s | 6.2 MB | 5 | 10 | 15370, 29919 | +0 ms |
