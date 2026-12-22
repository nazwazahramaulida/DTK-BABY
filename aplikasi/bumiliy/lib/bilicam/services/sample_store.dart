// Data latih disimpan lokal (hanya angka, tanpa foto).
import 'package:shared_preferences/shared_preferences.dart';

import '../processing/sample_csv.dart';

class SampleStore {
  static const _key = 'bilicam_samples_v1';
  static const _teamKey = 'bilicam_team_mode';

  /// Tombol "Simpan sebagai data latih" hanya muncul kalau ini menyala.
  Future<bool> teamMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_teamKey) ?? false;
  }

  Future<void> setTeamMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_teamKey, value);
  }

  Future<List<String>> rows() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  Future<int> add(String row) async {
    final prefs = await SharedPreferences.getInstance();
    final list = [...prefs.getStringList(_key) ?? <String>[], row];
    await prefs.setStringList(_key, list);
    return list.length;
  }

  Future<String> csv() async => [csvHeader, ...await rows()].join('\n');
}
