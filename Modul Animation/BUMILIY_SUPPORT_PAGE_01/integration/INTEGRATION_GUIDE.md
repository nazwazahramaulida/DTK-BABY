# Panduan integrasi `bumiliy_education`

Target: repo `syalfa-ui/DTK-BABY`, commit `be4390d`, aplikasi `aplikasi/bumiliy/` (Flutter 3.47.x, Dart ^3.13.7).

## Langkah

1. **Salin paket**: `flutter_package/` → `aplikasi/packages/bumiliy_education/`.
2. **Tambah dependency** (`aplikasi/bumiliy/pubspec.yaml`, di bawah `dependencies:`):
   ```yaml
   bumiliy_education:
     path: ../packages/bumiliy_education
   ```
3. **Tambah satu menu** di `EducationScreen` (patch sudah menyiapkannya), atau panggil dari tombol mana pun:
   ```dart
   import 'package:bumiliy_education/bumiliy_education.dart' show BumiliyEducation;
   Navigator.of(context).push(BumiliyEducation.route());
   ```
4. `flutter pub get` lalu `flutter run`.

Langkah 2 dan 3 sudah ada di `integration_patch.diff`. Dari root repo:
```bash
git checkout -b feature/bumiliy-education      # jangan langsung di main
git apply --check integration/integration_patch.diff
git apply integration/integration_patch.diff
```
Patch telah diuji dengan `git apply --check` terhadap salinan tree commit `be4390d`.

## Apa yang diubah patch

| File | Perubahan |
|---|---|
| `aplikasi/bumiliy/pubspec.yaml` | +2 baris: dependency path `bumiliy_education` |
| `aplikasi/bumiliy/lib/main.dart` | +1 import (`show BumiliyEducation`), +1 kartu "Pusat Edukasi Bumiliy" di bawah judul "Edukasi" |

Tidak ada baris yang dihapus. Import memakai `show BumiliyEducation` agar nama kelas paket (mis. `Article`) tidak bentrok
dengan kelas `Article` milik `main.dart`.

## Opsi lain (tidak ada di patch, perlu persetujuan tim)

- Mengganti isi tab Edukasi: `const EducationScreen()` → `BumiliyEducation.center(showAppBar: false)` di `MainShell`.
- Kategori Beranda (`EducationScreen(filter: 'Bilirubin')`) dapat diarahkan ke `BumiliyEducation.route(initialModule: 'bilirubin')`
  atau `initialModule: 'cleft'`.

## Konfigurasi host yang diperlukan

- Tidak ada API key, server, atau izin baru. Semua konten offline di aset paket.
- Android: `video_player` dan `audioplayers` memakai pemutar platform; tidak perlu izin tambahan untuk aset lokal.
- iOS/macOS: tidak perlu konfigurasi tambahan untuk aset lokal.
- Flag Mode Penelitian: berikan `EducationHost` dengan `isResearchParticipant` dari data persetujuan riset milik aplikasi.
  Tanpa adaptor, nilainya `false` dan panduan riset (ART-B10) tidak tampil.

## Yang belum dibuktikan

Modul tidak dapat dikompilasi di lingkungan pembuatannya (tidak ada Flutter SDK; pub.dev tidak dapat diakses dari shell).
Sintaks Dart dicek dengan parser tree-sitter. Jalankan di laptop/CI:
```bash
cd aplikasi/packages/bumiliy_education && flutter pub get && flutter test
cd ../../bumiliy && flutter pub get && flutter analyze --no-fatal-infos --no-fatal-warnings && flutter build apk --debug
```
Bila ada error compile, laporkan file dan baris; status `INTEGRATED` baru boleh diisi setelah build dan uji di perangkat berhasil.
