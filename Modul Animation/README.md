# BUMILIY Education & Animation Module (DTK-BABY)

Modul milik PIC **Modul Edukasi dan Animasi** untuk aplikasi Bumiliy / NewbornCare Assistant
(repo `syalfa-ui/DTK-BABY`, aplikasi di `aplikasi/bumiliy/`). Isinya hanya pekerjaan modul ini:
Education Center, modul Bilirubin dan Celah Bibir & Langit-langit, artikel editorial, narasi suara AI,
video animasi 3D dengan subtitle dan kuis interaktif, glosarium, sumber, metadata, serta pemetaan aset.
Tidak ada kode Skrining/Bilicam, profil, histori, autentikasi, routing global, atau fitur anggota tim lain.

> Status konten: semua artikel, narasi, dan video adalah **draf yang menunggu review klinis**.
> Status itu disimpan di metadata internal dan **tidak** ditampilkan sebagai label di halaman pengguna.
> Halaman artikel dan video memakai pesan keselamatan yang ramah (lihat `documentation/CLINICAL_SAFETY.md`).

## Isi

| Folder / file | Isi |
|---|---|
| `flutter_package/` | Paket Flutter lokal `bumiliy_education` (kode, aset runtime, test) |
| `integration/` | Patch integrasi, potongan dependency, contoh route & entrypoint, panduan integrasi |
| `content/` | Sumber konten: artikel (md/docx/json, source map, pertanyaan review), storyboard & metadata video, paket narasi video, subtitle, glosarium, referensi, katalog produksi, kode sumber video |
| `media_sources/` | `asset_register.csv`, `visual_source_register.csv`, `article_video_image_map.csv` |
| `documentation/` | Status konten, produksi audio & video, keselamatan klinis, laporan QA, dependency, kompatibilitas repo |
| `MODULE_MANIFEST.json` | Daftar semua file + checksum + status per item (CONTENT_READY / AUDIO_READY / VIDEO_READY / INTEGRATED / BLOCKED) |
| `CHANGELOG.md`, `LICENSES.md`, `SHA256SUMS.txt` | Riwayat perubahan, lisensi, checksum |

## Struktur paket Flutter

```
flutter_package/
  pubspec.yaml                 name: bumiliy_education (video_player, audioplayers, shared_preferences)
  lib/bumiliy_education.dart   API publik (BumiliyEducation.route / .center / .routes)
  lib/src/host/                adaptor host: tema, navigasi, flag peserta Mode Penelitian
  lib/src/models/              katalog, artikel, video + kuis, narasi (timestamp per kata)
  lib/src/data/                pemuat JSON dari aset paket (dengan cache)
  lib/src/services/            progres lokal (shared_preferences): artikel dibaca, video, bintang kuis, checklist
  lib/src/articles/            halaman artikel editorial (glosarium dapat diketuk, gambar, checklist, sumber)
  lib/src/audio/               pemutar narasi: sapaan sesuai jam lokal lalu narasi, sorotan kata
  lib/src/videos/              pemutar video + subtitle VTT + penanda kuis
  lib/src/quiz/                logika kuis (2/1/0 bintang) dan overlay kuis
  lib/src/animations/          timeline kuning 24 jam dan peta tubuh interaktif
  lib/src/widgets/             Education Center, glosarium, safety note
  assets/education/            catalog, articles, narration, greetings, videos, illustrations, thumbnails, glossary
  test/                        test katalog, aturan kuis, timestamp narasi
```

## Memasang ke repository (perubahan host minimal)

1. Salin `flutter_package/` menjadi `aplikasi/packages/bumiliy_education/` di repo DTK-BABY
   (di luar folder aplikasi, sehingga `flutter analyze` aplikasi tidak ikut menganalisis paket).
2. Terapkan patch dari root repo: `git apply integration/integration_patch.diff`
   (atau lakukan manual: tambah dependency path di `pubspec.yaml` dan satu menu di layar Edukasi; lihat `integration/INTEGRATION_GUIDE.md`).
3. `cd aplikasi/bumiliy && flutter pub get`
4. `flutter run` → tab **Edukasi** → kartu **Pusat Edukasi Bumiliy**.

Patch hanya menambah 1 import, 1 kartu menu, dan 1 dependency. Tidak ada fitur lama yang dihapus, `main.dart`
tidak ditulis ulang, dan routing, skrining, profil, histori, serta tema global tidak diubah.
Jangan commit/push/merge ke `main` tanpa persetujuan tim; uji dulu di branch.

## Memanggil Education Center

```dart
import 'package:bumiliy_education/bumiliy_education.dart' show BumiliyEducation;

Navigator.of(context).push(BumiliyEducation.route());                    // halaman penuh
Navigator.of(context).push(BumiliyEducation.route(initialModule: 'cleft'));
BumiliyEducation.center(showAppBar: false);                              // sebagai isi tab (opsional)
```
Adaptor opsional (`EducationHost`): tema dari `ThemeData` aplikasi, navigasi `Navigator`, nama sapaan "Bunda",
dan `isResearchParticipant` (default `false`; ART-B10 hanya tampil bila `true`). Contoh: `integration/education_entrypoint.example.dart`.

## Menjalankan dan menguji

- Test paket: `cd aplikasi/packages/bumiliy_education && flutter test` (katalog, aturan bintang kuis, timestamp narasi).
- Audio: buka artikel **Tanda Bahaya dan Kapan Mencari Pertolongan** (ART-B07) → tombol putar → sapaan sesuai jam lalu narasi;
  buka transkrip untuk melihat sorotan per kata.
- Video: Education Center → kartu video → video diputar dengan subtitle; di setiap penanda kuis video, audio, dan subtitle berhenti
  bersamaan, kuis muncul; setelah menjawab tekan **Lanjutkan Video**. Bintang: 2 (benar pertama), 1 (benar setelah coba lagi), 0 (salah dua kali/lewati).
- Animasi interaktif: ART-B03 (timeline 24 jam + peta tubuh), ART-B06/B07/B15 (peta tubuh).
- Build belum dijalankan di lingkungan pembuatan modul ini (tidak ada Flutter SDK). Jalankan `flutter analyze`, `flutter test`,
  dan `flutter build apk --debug` di laptop/CI sebelum menandai modul **INTEGRATED**.

## Yang tetap di aplikasi utama

`aplikasi/bumiliy/lib/main.dart` (termasuk `EducationScreen` lama dan 8 artikel lama), routing `MainShell`, tema global,
Skrining/Bilicam, `ResearchCameraScreen`, profil, histori, dan `AppStore` tetap milik aplikasi utama dan tidak disentuh,
kecuali 1 kartu menu tambahan dari patch.
