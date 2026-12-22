// Rapor: riwayat hasil yang disimpan pengguna. Disimpan lokal, hanya angka
// (tanpa foto).
import 'package:shared_preferences/shared_preferences.dart';

class SavedResult {
  const SavedResult({
    required this.time,
    required this.mgDl,
    required this.simulated,
    this.errorMgDl,
  });

  final DateTime time;
  final double mgDl;

  /// Galat rata-rata model pada data latih (null untuk angka simulasi).
  final double? errorMgDl;

  /// true: angka contoh dari mode demo, bukan dari model.
  final bool simulated;

  String encode() => [
    time.toIso8601String(),
    '$mgDl',
    errorMgDl == null ? '' : '$errorMgDl',
    simulated ? 'sim' : 'est',
  ].join('|');

  static SavedResult? decode(String line) {
    final p = line.split('|');
    if (p.length != 4) return null;
    final time = DateTime.tryParse(p[0]);
    final value = double.tryParse(p[1]);
    if (time == null || value == null) return null;
    return SavedResult(
      time: time,
      mgDl: value,
      errorMgDl: double.tryParse(p[2]),
      simulated: p[3] == 'sim',
    );
  }
}

class ResultStore {
  static const _key = 'bilicam_results_v1';

  Future<List<SavedResult>> all() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? const <String>[])
        .map(SavedResult.decode)
        .whereType<SavedResult>()
        .toList();
  }

  /// Mengembalikan jumlah hasil tersimpan setelah penambahan.
  Future<int> add(SavedResult result) async {
    final prefs = await SharedPreferences.getInstance();
    final list = [...prefs.getStringList(_key) ?? <String>[], result.encode()];
    await prefs.setStringList(_key, list);
    return list.length;
  }
}
