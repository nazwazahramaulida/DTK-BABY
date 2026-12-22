// CONTOH adaptor host. Semua bagian bersifat opsional; tanpa adaptor, modul memakai
// tema aplikasi yang sedang aktif, Navigator bawaan, dan pengguna umum (bukan peserta riset).
import 'package:flutter/material.dart';
import 'package:bumiliy_education/bumiliy_education.dart';

class BumiliyHostAdapter extends EducationHost {
  const BumiliyHostAdapter({required this.researchParticipant});

  /// Isi dari data aplikasi (misalnya status persetujuan riset yang disimpan tim).
  /// Default modul: false. Panduan Mode Penelitian (ART-B10) hanya tampil bila true.
  final bool researchParticipant;

  @override
  bool get isResearchParticipant => researchParticipant;

  @override
  String get parentName => 'Bunda';

  // Adaptor tema: ambil warna dari ThemeData aplikasi (default), atau tetapkan sendiri.
  @override
  EducationPalette palette(BuildContext context) => EducationPalette.fromTheme(Theme.of(context));

  // Adaptor navigasi: ganti bila tim memakai router lain.
  @override
  Future<T?> push<T>(BuildContext context, Widget page, {required String name}) =>
      Navigator.of(context).push<T>(MaterialPageRoute<T>(settings: RouteSettings(name: name), builder: (_) => page));
}

// Sebagai halaman penuh:
//   Navigator.of(context).push(BumiliyEducation.route(host: const BumiliyHostAdapter(researchParticipant: false)));
//
// Sebagai isi tab Edukasi (opsional, hanya jika tim setuju mengganti tab lama):
//   BumiliyEducation.center(showAppBar: false, host: const BumiliyHostAdapter(researchParticipant: false))
