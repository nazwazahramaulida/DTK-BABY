# Kompatibilitas dengan repository DTK-BABY

Diperiksa terhadap `syalfa-ui/DTK-BABY` commit `be4390d` ("feat: add bumiliy app and GitHub Actions APK build").

| Aspek | Repo | Modul |
|---|---|---|
| Lokasi aplikasi | `aplikasi/bumiliy/` | paket di `aplikasi/packages/bumiliy_education/` (path dependency `../packages/bumiliy_education`) |
| SDK | Dart `^3.13.7`; CI Flutter 3.47.9 | Dart `^3.13.7`, Flutter `>=3.47.0` |
| Analisis CI | `flutter analyze --no-fatal-infos --no-fatal-warnings` di `aplikasi/bumiliy` | paket di luar folder aplikasi; `analysis_options.yaml` paket tanpa set lint tambahan |
| Build CI | `flutter build apk --debug` | paket ikut dikompilasi melalui path dependency |
| Tema | Material 3, seed `#D94F83`, latar `#FFF5F7`, teks `#542137`, Nunito | warna dibaca dari `ThemeData` host (`EducationPalette.fromTheme`), default palet yang sama |
| Navigasi | `MainShell` IndexedStack; `Navigator.push` + `MaterialPageRoute` | `Navigator.push` (dapat diganti lewat `EducationHost.push`) |
| Edukasi lama | `EducationScreen` + 8 artikel lama di `main.dart` | tidak diubah; patch hanya menambah 1 kartu menu |
| Skrining/riset | `ResearchCameraScreen`, belum ada flag peserta riset | modul tidak memanggil skrining; flag riset lewat `EducationHost.isResearchParticipant` (default `false`) |
| Penyimpanan | `shared_preferences` (AppStore) | kunci terpisah berawalan `bumiliy_edu.` |
| Nama kelas | `main.dart` punya kelas `Article` | patch mengimpor `show BumiliyEducation` saja, jadi tidak ada bentrok nama |

## Ukuran aset

Video MP4 720×1280 (H.264) dan narasi MP3 menambah ukuran APK; angka pastinya ada di `MODULE_MANIFEST.json`
(`asset_bytes`). Bila perlu mengecilkan APK, video dapat dipindah ke unduhan terpisah tanpa mengubah format metadata.

## Belum diverifikasi

Kompilasi dan uji perangkat belum dijalankan (lihat `integration/INTEGRATION_GUIDE.md`). Status `INTEGRATED` = `false`
sampai tim menjalankan build dan test.
