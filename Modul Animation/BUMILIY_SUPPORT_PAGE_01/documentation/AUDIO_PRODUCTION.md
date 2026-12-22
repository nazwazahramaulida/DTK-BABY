# Produksi audio narasi

## Profil suara (terkunci, disetujui PIC — v6)

| Profil | Dipakai untuk | Pengaturan |
|---|---|---|
| `BUMILIY-VOICE-ARTICLE-C` | Artikel (ART-B07) dan 4 sapaan | VoxCPM2, tempo referensi 0.79×, cfg 2.0, timesteps 10, seed 42 |
| `BUMILIY-VOICE-VIDEO-B` | 16 narasi video VTOP | VoxCPM2, tempo referensi 0.80×, cfg 2.0, timesteps 10, seed 42 |

Tidak ada eksperimen suara, perubahan tempo/karakter, atau pemilihan suara baru. Tidak memakai ElevenLabs atau layanan berbayar.

## Setiap audio final berisi

`<ID>.mp3` (48 kHz, 192 kbps, mono), `<ID>.words.json` (timestamp per kata), `<ID>.paragraphs.json`, `<ID>.pauses.json`,
`<ID>.meta.json` (identitas profil, sha256, QA, label suara AI), `<ID>.script.txt` (naskah), `<ID>.spoken.txt` (teks lisan).

- Artikel & sapaan: `flutter_package/assets/education/narration/ART-B07/`, `.../greetings/GREET-*/` (dibundel di aplikasi).
- Narasi video: `content/videos/narration/VTOP-*/` (sumber & QA; audionya sudah tertanam di MP4, jadi tidak dibundel dua kali).
- Master WAV 48 kHz dan potongan mentah tidak dibundel; tersimpan di backup produksi (`meta.json` mencatat sha256 WAV).

## Penyelarasan dan QA

- Forced aligner produksi: `indonesian-nlp/wav2vec2-large-xlsr-indonesian` (Apache-2.0). Aligner MMS non-komersial tidak dipakai.
- Pemeriksaan: Whisper large-v3-turbo (WER terhadap teks lisan), pengukuran jeda koma/kalimat/paragraf, skor kata rendah,
  drift identitas ECAPA, tempo per paragraf.
- Model VoxCPM2 (±4,6 GB) tidak dimasukkan ke aset runtime.

## Batch

| Batch | Isi |
|---|---|
| batch01 | ART-B07, 4 sapaan, VTOP-B01–B10 |
| batch02 | VTOP-C01, C02, C03, C04, C08, C10 |
| batch03 (22 Des) | Keputusan PIC: C01 (gabung jenis celah, tanpa sintesis), C02 (audio penyebab lama, tanpa sintesis), C03 (5 paragraf baru), C08 (paragraf 3), ART-B07 (paragraf 10) |

Hanya 7 paragraf yang disintesis ulang di batch03; semua audio lain yang sudah disetujui dipakai apa adanya.
Hasil QA per audio: `documentation/QA_REPORT.md`. Katalog produksi dan log batch: `content/catalog/`.
