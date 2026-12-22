import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Kesalahan yang pesannya boleh ditampilkan ke pengguna.
class BackendException implements Exception {
  const BackendException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Tempat akun dan data disimpan.
///
/// Semua layar hanya memakai kelas ini lewat AppStore. Aplikasi memakai
/// SupabaseBackend (online). LocalBackend hanya untuk uji tanpa internet.
abstract class Backend {
  /// Akun yang masih masuk, atau null.
  Future<Account?> restoreSession();

  Future<Account> register({
    required String name,
    required String email,
    required String password,
  });

  Future<Account> signIn({required String email, required String password});

  Future<void> signOut();

  /// Kirim kode reset kata sandi ke email.
  Future<void> sendResetCode(String email);

  /// Ganti kata sandi dengan kode dari email, lalu langsung masuk.
  Future<Account> resetPassword({
    required String email,
    required String code,
    required String password,
  });

  Future<void> save(Account account);
}

/// Untuk uji: semua data disimpan di HP ini, tanpa internet.
/// Data hilang kalau aplikasi dihapus dan tidak pindah ke HP lain.
class LocalBackend implements Backend {
  static const _session = 'nc_session';

  String _accountKey(String email) => 'nc_account_$email';
  String _loginKey(String email) => 'nc_login_$email';
  String _clean(String email) => email.trim().toLowerCase();

  /// Kata sandi tidak disimpan apa adanya, hanya hash bergaram.
  String _hash(String password, String salt) {
    final mac = Hmac(sha256, utf8.encode(password));
    var digest = mac.convert(utf8.encode(salt)).bytes;
    for (var i = 0; i < 5000; i++) {
      digest = mac.convert(digest).bytes;
    }
    return base64Encode(digest);
  }

  Account? _read(SharedPreferences prefs, String email) {
    final text = prefs.getString(_accountKey(email));
    if (text == null) return null;
    return Account.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }

  @override
  Future<Account?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_session);
    return email == null ? null : _read(prefs, email);
  }

  @override
  Future<Account> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _clean(email);
    if (prefs.containsKey(_loginKey(key))) {
      throw const BackendException('Email ini sudah terdaftar. Coba masuk.');
    }
    final random = Random.secure();
    final salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
    final account = Account(id: key, name: name.trim(), email: key);
    await save(account);
    await prefs.setStringList(_loginKey(key), [salt, _hash(password, salt)]);
    await prefs.setString(_session, key);
    return account;
  }

  @override
  Future<Account> signIn({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _clean(email);
    final login = prefs.getStringList(_loginKey(key));
    final account = login == null ? null : _read(prefs, key);
    if (login == null ||
        account == null ||
        _hash(password, login[0]) != login[1]) {
      throw const BackendException('Email atau kata sandi salah.');
    }
    await prefs.setString(_session, key);
    return account;
  }

  @override
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_session);
  }

  static const _noReset = BackendException(
    'Reset kata sandi hanya bisa lewat akun online.',
  );

  @override
  Future<void> sendResetCode(String email) async => throw _noReset;

  @override
  Future<Account> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async => throw _noReset;

  @override
  Future<void> save(Account account) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _accountKey(account.email),
      jsonEncode(account.toJson()),
    );
  }
}
