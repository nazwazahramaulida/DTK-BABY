import 'package:flutter/widgets.dart';

import 'backend.dart';
import 'ids.dart';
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

  Future<void> sendResetCode(String email) => _backend.sendResetCode(email);

  Future<void> resetPassword(String email, String code, String password) async {
    _account = await _backend.resetPassword(
      email: email,
      code: code,
      password: password,
    );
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

  Future<void> _queue = Future.value();

  /// Simpan dulu, baru tampilkan, supaya layar tidak mendahului data.
  /// Bergiliran, supaya dua perubahan cepat tidak saling menimpa.
  /// Gagal menyimpan = BackendException; layar menangkapnya lewat trySave.
  Future<void> _update(Account Function(Account now) change) {
    final owner = _account!.id;
    final job = _queue.then((_) async {
      final now = _account;
      if (now == null || now.id != owner) return;
      final next = change(now);
      await _backend.save(next);
      if (_account?.id != owner) return;
      _account = next;
      notifyListeners();
    });
    _queue = job.catchError((_) {});
    return job;
  }

  Future<void> rename(String name) =>
      _update((a) => a.copyWith(name: name.trim()));

  Future<void> saveBaby(Baby baby) => _update((a) => a.copyWith(baby: baby));

  Future<void> addExam({
    required ExamType type,
    required DateTime time,
    required double mgDl,
    String note = '',
  }) {
    final exam = Exam(
      id: newId(),
      type: type,
      time: time,
      mgDl: mgDl,
      note: note.trim(),
    );
    return _update((a) => a.copyWith(exams: [...a.exams, exam]));
  }

  Future<void> deleteExam(String id) => _update(
    (a) => a.copyWith(
      exams: [
        for (final e in a.exams)
          if (e.id != id) e,
      ],
    ),
  );

  Future<void> addVisit(String title, String place, DateTime date) {
    final visit = Visit(
      id: newId(),
      title: title.trim(),
      place: place.trim(),
      date: date,
    );
    return _update((a) => a.copyWith(visits: [...a.visits, visit]));
  }

  Future<void> deleteVisit(String id) => _update(
    (a) => a.copyWith(
      visits: [
        for (final v in a.visits)
          if (v.id != id) v,
      ],
    ),
  );

  Future<void> saveDoctorNote(String note) =>
      _update((a) => a.copyWith(doctorNote: note.trim()));

  Future<void> toggleArticle(String id) => _update((a) {
    final saved = {...a.savedArticles};
    if (!saved.remove(id)) saved.add(id);
    return a.copyWith(savedArticles: saved);
  });

  Future<void> cycleTextScale() =>
      _update((a) => a.copyWith(textScale: (a.textScale + 2) % 6));
}

/// Dipasang sekali di main.dart, di atas semua layar.
class StoreScope extends InheritedNotifier<AppStore> {
  StoreScope({super.key, required super.child})
    : super(notifier: AppStore.instance);
}
