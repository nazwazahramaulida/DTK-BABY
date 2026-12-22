import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'backend.dart';
import 'ids.dart';
import 'models.dart';
import 'supabase_config.dart';

/// Akun dan data disimpan online di Supabase.
///
/// Tabel: profiles (nama Bunda), children (bayi), bilirubin_exams, visits,
/// care_settings. Tiap Bunda hanya bisa membuka datanya sendiri (RLS).
/// Salinan terakhir ada di HP supaya riwayat tetap terbaca tanpa internet.
class SupabaseBackend implements Backend {
  static const _cacheKey = 'nc_online_cache';
  static const _timeout = Duration(seconds: 15);

  bool _ready = false;

  /// Keadaan terakhir di database. Dipakai untuk mengirim yang berubah saja.
  Account? _saved;
  String? _childId;

  SupabaseClient get _db => Supabase.instance.client;
  GoTrueClient get _auth => _db.auth;

  @override
  Future<Account?> restoreSession() async {
    if (!_ready) {
      await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
      _ready = true;
    }
    final user = _auth.currentUser;
    if (user == null) return null;
    final cached = await _readCache(user.id);
    try {
      // Ada salinan di HP: jangan membuat Bunda menunggu lama.
      return await _load(
        user,
        timeout: cached == null ? _timeout : const Duration(seconds: 4),
      );
    } on BackendException {
      if (_auth.currentSession == null) {
        await _clearCache();
        return null;
      }
      if (cached == null) rethrow;
      // Tidak ada internet: tampilkan salinan terakhir.
      _childId = cached.$1;
      return _saved = cached.$2;
    }
  }

  @override
  Future<Account> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _guard(
      () => _auth.signUp(
        email: _clean(email),
        password: password,
        data: {'full_name': name.trim()},
      ),
    );
    final user = response.user;
    if (user != null && response.session != null) return _load(user);
    // Konfirmasi email menyala: belum bisa masuk sebelum tautan dibuka.
    if (user?.identities?.isEmpty ?? false) {
      throw const BackendException('Email ini sudah terdaftar. Coba masuk.');
    }
    throw const BackendException(
      'Akun sudah dibuat. Buka email dari kami, tekan tautannya, lalu masuk.',
    );
  }

  @override
  Future<Account> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _guard(
      () => _auth.signInWithPassword(email: _clean(email), password: password),
    );
    return _load(response.user!);
  }

  @override
  Future<void> signOut() async {
    _saved = null;
    _childId = null;
    await _clearCache();
    try {
      await _auth.signOut().timeout(_timeout);
    } catch (e) {
      // Sesi di HP sudah dihapus lebih dulu, jadi aman walau tanpa internet.
      debugPrint('Keluar tanpa kabar ke server: ${e.runtimeType}');
    }
  }

  @override
  Future<void> sendResetCode(String email) =>
      _guard(() => _auth.resetPasswordForEmail(_clean(email)));

  @override
  Future<Account> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {
    // Kode hanya berlaku sekali. Kalau tadi kodenya sudah diterima tapi kata
    // sandinya ditolak, percobaan berikutnya langsung ke kata sandi.
    if (_auth.currentUser?.email != _clean(email)) {
      await _guard(
        () => _auth.verifyOTP(
          email: _clean(email),
          token: code.trim(),
          type: OtpType.recovery,
        ),
      );
    }
    await _guard(() async {
      try {
        await _auth.updateUser(UserAttributes(password: password));
      } on AuthException catch (e) {
        // Sama dengan kata sandi lama: tidak masalah, tetap bisa masuk.
        if (e.code != 'same_password') rethrow;
      }
    });
    return _load(_auth.currentUser!);
  }

  /// Kirim hanya bagian yang berubah.
  @override
  Future<void> save(Account next) async {
    final old = _saved!;
    await _guard(() async {
      if (next.name != old.name) {
        await _db
            .from('profiles')
            .update({'full_name': next.name})
            .eq('id', next.id);
      }
      final baby = next.baby;
      if (baby != null && !identical(baby, old.baby)) {
        final id = _childId ??= newId();
        await _db.from('children').upsert(_babyRow(baby, id, next.id));
      }
      await _syncList(
        'bilirubin_exams',
        {for (final e in old.exams) e.id: () => _examRow(e)},
        {for (final e in next.exams) e.id: () => _examRow(e)},
      );
      await _syncList(
        'visits',
        {for (final v in old.visits) v.id: () => _visitRow(v)},
        {for (final v in next.visits) v.id: () => _visitRow(v)},
      );
      if (next.doctorNote != old.doctorNote ||
          next.textScale != old.textScale ||
          !setEquals(next.savedArticles, old.savedArticles)) {
        await _db.from('care_settings').upsert({
          'user_id': next.id,
          'doctor_note': next.doctorNote,
          'saved_articles': next.savedArticles.toList(),
          'text_scale': next.textScale,
        });
      }
    });
    _saved = next;
    await _writeCache(next);
  }

  /// Hasil dan jadwal hanya bisa ditambah atau dihapus, tidak diubah.
  Future<void> _syncList(
    String table,
    Map<String, Map<String, dynamic> Function()> old,
    Map<String, Map<String, dynamic> Function()> next,
  ) async {
    final added = [
      for (final MapEntry(:key, :value) in next.entries)
        if (!old.containsKey(key)) value(),
    ];
    final removed = old.keys.where((id) => !next.containsKey(id)).toList();
    if (added.isNotEmpty) await _db.from(table).insert(added);
    if (removed.isNotEmpty) {
      await _db.from(table).delete().inFilter('id', removed);
    }
  }

  Future<Account> _load(User user, {Duration timeout = _timeout}) async {
    final (childId, account) = await _guard(timeout: timeout, () async {
      final (profile, child, settings) = await (
        _db
            .from('profiles')
            .select('full_name')
            .eq('id', user.id)
            .maybeSingle(),
        _db
            .from('children')
            .select('*, bilirubin_exams(*), visits(*)')
            .eq('user_id', user.id)
            .order('created_at', ascending: true)
            .limit(1)
            .maybeSingle(),
        _db.from('care_settings').select().eq('user_id', user.id).maybeSingle(),
      ).wait;
      List<T> rows<T>(String key, T Function(Map<String, dynamic>) read) => [
        for (final row in child?[key] as List? ?? const [])
          read(row as Map<String, dynamic>),
      ];
      final account = Account(
        id: user.id,
        name:
            profile?['full_name'] as String? ??
            user.userMetadata?['full_name'] as String? ??
            'Bunda',
        email: user.email ?? '',
        baby: child == null ? null : _readBaby(child),
        exams: rows('bilirubin_exams', _readExam),
        visits: rows('visits', _readVisit),
        doctorNote: settings?['doctor_note'] as String? ?? '',
        savedArticles: {
          for (final id in settings?['saved_articles'] as List? ?? const [])
            id as String,
        },
        textScale: settings?['text_scale'] as int? ?? 0,
      );
      return (child?['id'] as String?, account);
    });
    _childId = childId;
    _saved = account;
    await _writeCache(account);
    return account;
  }

  /// Ubah semua kegagalan menjadi pesan yang bisa dibaca Bunda.
  Future<T> _guard<T>(
    Future<T> Function() run, {
    Duration timeout = _timeout,
  }) async {
    try {
      return await run().timeout(timeout);
    } catch (error) {
      final e = error is ParallelWaitError ? _first(error) : error;
      debugPrint('Supabase: ${e.runtimeType}');
      throw BackendException(_message(e));
    }
  }

  Object? _first(ParallelWaitError e) {
    final (a, b, c) = e.errors as (AsyncError?, AsyncError?, AsyncError?);
    return (a ?? b ?? c)?.error;
  }

  String _message(Object? e) {
    const offline = 'Tidak tersambung. Cek internet, lalu coba lagi.';
    if (e is AuthRetryableFetchException) return offline;
    if (e is AuthException) {
      return switch (e.code) {
        'invalid_credentials' => 'Email atau kata sandi salah.',
        'user_already_exists' ||
        'email_exists' => 'Email ini sudah terdaftar. Coba masuk.',
        'email_not_confirmed' =>
          'Email belum dikonfirmasi. Tekan tautan di emailmu dulu.',
        'email_address_invalid' ||
        'validation_failed' => 'Email ini tidak bisa dipakai. Cek lagi.',
        'email_address_not_authorized' =>
          'Email belum bisa dikirim ke alamat ini. Hubungi tim aplikasi.',
        'over_email_send_rate_limit' || 'over_request_rate_limit' =>
          'Terlalu banyak percobaan. Tunggu sebentar, lalu coba lagi.',
        'weak_password' => 'Kata sandi terlalu mudah ditebak. Coba yang lain.',
        'otp_expired' => 'Kode salah atau sudah tidak berlaku.',
        _ => 'Belum berhasil. Coba lagi sebentar lagi.',
      };
    }
    if (e is PostgrestException) {
      return _auth.currentSession == null
          ? 'Sesi sudah habis. Keluar akun, lalu masuk lagi.'
          : 'Data belum tersimpan. Coba lagi sebentar lagi.';
    }
    return offline;
  }

  String _clean(String email) => email.trim().toLowerCase();

  // Salinan di HP. Dihapus saat keluar akun.

  Future<void> _writeCache(Account account) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cacheKey,
      jsonEncode({'childId': _childId, 'account': account.toJson()}),
    );
  }

  Future<(String?, Account)?> _readCache(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_cacheKey);
    if (text == null) return null;
    final json = jsonDecode(text) as Map<String, dynamic>;
    final account = Account.fromJson(json['account'] as Map<String, dynamic>);
    if (account.id != userId) return null;
    return (json['childId'] as String?, account);
  }

  Future<void> _clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey);
  }
}

// Baris tabel <-> model. Jam disimpan dalam UTC, ditampilkan dalam jam HP.

String _utc(DateTime t) => t.toUtc().toIso8601String();
DateTime _local(Object? text) => DateTime.parse(text! as String).toLocal();
String _day(DateTime t) =>
    DateTime.utc(t.year, t.month, t.day).toIso8601String().substring(0, 10);

Map<String, dynamic> _babyRow(Baby b, String id, String userId) => {
  'id': id,
  'user_id': userId,
  'name': b.name,
  'birth_date': _day(b.birth),
  'birth_at': _utc(b.birth),
  'sex': b.gender.toLowerCase(),
  'gestation_weeks': b.gestationWeeks,
  'birth_weight_gram': b.birthWeightGram,
  'watch_bilirubin': b.watchBilirubin,
  'watch_cleft': b.watchCleft,
  'cleft_operated': b.cleftOperated,
};

Baby _readBaby(Map<String, dynamic> r) => Baby(
  name: r['name'] as String,
  birth: r['birth_at'] == null
      ? DateTime.parse(r['birth_date'] as String)
      : _local(r['birth_at']),
  gender: r['sex'] == 'laki-laki' ? 'Laki-laki' : 'Perempuan',
  gestationWeeks: r['gestation_weeks'] as int?,
  birthWeightGram: r['birth_weight_gram'] as int?,
  watchBilirubin: r['watch_bilirubin'] as bool,
  watchCleft: r['watch_cleft'] as bool,
  cleftOperated: r['cleft_operated'] as bool,
);

Exam _readExam(Map<String, dynamic> r) => Exam(
  id: r['id'] as String,
  type: ExamType.values.byName(r['type'] as String),
  time: _local(r['taken_at']),
  mgDl: (r['mg_dl'] as num).toDouble(),
  note: r['note'] as String,
);

Visit _readVisit(Map<String, dynamic> r) => Visit(
  id: r['id'] as String,
  title: r['title'] as String,
  place: r['place'] as String,
  date: DateTime.parse(r['visit_date'] as String),
);

extension on SupabaseBackend {
  Map<String, dynamic> _examRow(Exam e) => {
    'id': e.id,
    'child_id': _childId,
    'type': e.type.name,
    'taken_at': _utc(e.time),
    'mg_dl': double.parse(e.mgDl.toStringAsFixed(2)),
    'note': e.note,
  };

  Map<String, dynamic> _visitRow(Visit v) => {
    'id': v.id,
    'child_id': _childId,
    'title': v.title,
    'place': v.place,
    'visit_date': _day(v.date),
  };
}
