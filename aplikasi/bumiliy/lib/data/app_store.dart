import 'package:flutter/widgets.dart';

import 'backend.dart';
import 'models.dart';

/// Keadaan aplikasi yang dipakai semua layar.
class AppStore extends ChangeNotifier {
  AppStore._();
  static final instance = AppStore._();

  /// Dipakai di dalam build(): layar ikut berubah saat data berubah.
  static AppStore watch(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;

  late Backend _backend;
  Account? _account;

  /// Menu bawah: 0 Beranda, 1 Edukasi, 2 Riwayat, 3 Profil.
  int tab = 0;

  Account? get account => _account;
  Baby? get baby => _account?.baby;

  /// Urut menurut waktu pemeriksaan, paling lama dulu.
  List<Exam> get exams =>
      [...?_account?.exams]..sort((a, b) => a.time.compareTo(b.time));

  List<Visit> get visits =>
      [...?_account?.visits]..sort((a, b) => a.date.compareTo(b.date));

  Future<void> init(Backend backend) async {
    _backend = backend;
    try {
      _account = await backend.restoreSession();
    } catch (e) {
      debugPrint('Sesi tidak bisa dibuka: $e');
      _account = null;
    }
    tab = 0;
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    _account = await _backend.register(
      name: name,
      email: email,
      password: password,
    );
    tab = 0;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    _account = await _backend.signIn(email: email, password: password);
    tab = 0;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _backend.signOut();
    _account = null;
    tab = 0;
    notifyListeners();
  }

  void openTab(int value) {
    tab = value;
    notifyListeners();
  }

  /// Simpan dulu, baru tampilkan, supaya layar tidak mendahului data.
  Future<void> _update(Account next) async {
    await _backend.save(next);
    _account = next;
    notifyListeners();
  }

  Future<void> rename(String name) =>
      _update(_account!.copyWith(name: name.trim()));

  Future<void> saveBaby(Baby baby) => _update(_account!.copyWith(baby: baby));

  Future<void> addExam({
    required ExamType type,
    required DateTime time,
    required double mgDl,
    String note = '',
  }) {
    final exam = Exam(
      id: _newId(),
      type: type,
      time: time,
      mgDl: mgDl,
      note: note.trim(),
    );
    return _update(_account!.copyWith(exams: [..._account!.exams, exam]));
  }

  Future<void> deleteExam(String id) => _update(
    _account!.copyWith(
      exams: [
        for (final e in _account!.exams)
          if (e.id != id) e,
      ],
    ),
  );

  Future<void> addVisit(String title, String place, DateTime date) => _update(
    _account!.copyWith(
      visits: [
        ..._account!.visits,
        Visit(
          id: _newId(),
          title: title.trim(),
          place: place.trim(),
          date: date,
        ),
      ],
    ),
  );

  Future<void> deleteVisit(String id) => _update(
    _account!.copyWith(
      visits: [
        for (final v in _account!.visits)
          if (v.id != id) v,
      ],
    ),
  );

  Future<void> saveDoctorNote(String note) =>
      _update(_account!.copyWith(doctorNote: note.trim()));

  Future<void> toggleArticle(String id) {
    final saved = {..._account!.savedArticles};
    if (!saved.remove(id)) saved.add(id);
    return _update(_account!.copyWith(savedArticles: saved));
  }

  Future<void> cycleTextScale() =>
      _update(_account!.copyWith(textScale: (_account!.textScale + 2) % 6));

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();
}

/// Dipasang sekali di main.dart, di atas semua layar.
class StoreScope extends InheritedNotifier<AppStore> {
  StoreScope({super.key, required super.child})
    : super(notifier: AppStore.instance);
}
