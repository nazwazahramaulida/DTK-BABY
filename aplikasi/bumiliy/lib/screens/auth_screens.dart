import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/backend.dart';
import '../widgets/common.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? _checkEmail(String? v) => _emailPattern.hasMatch((v ?? '').trim())
    ? null
    : 'Tulis email yang benar, misalnya nama@email.com';

/// Kolom kata sandi dengan tombol lihat/sembunyikan.
class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.controller,
    required this.hint,
    required this.validator,
    required this.isNew,
  });
  final TextEditingController controller;
  final String hint;
  final FormFieldValidator<String> validator;
  final bool isNew;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: _hidden,
    validator: widget.validator,
    autofillHints: [
      widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
    ],
    decoration: InputDecoration(
      hintText: widget.hint,
      suffixIcon: IconButton(
        tooltip: _hidden ? 'Lihat kata sandi' : 'Sembunyikan kata sandi',
        onPressed: () => setState(() => _hidden = !_hidden),
        icon: Icon(
          _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      ),
    ),
  );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _agree = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!_agree) {
      showMessage(context, 'Centang persetujuan penyimpanan data dulu, ya.');
      return;
    }
    setState(() => _busy = true);
    try {
      await AppStore.instance.register(_name.text, _email.text, _password.text);
      if (!mounted) return;
      // Layar pertama sudah berganti ke form data bayi.
      Navigator.of(context).popUntil((r) => r.isFirst);
    } on BackendException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: PageFrame(
      title: 'Buat akun Bunda',
      subtitle: 'Cukup satu akun. Semua data si kecil tersimpan di dalamnya.',
      bottom: [
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(_busy ? 'Sebentar...' : 'Lanjut'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const SignInScreen()),
          ),
          child: const Text('Sudah punya akun? Masuk'),
        ),
      ],
      children: [
        Field(
          label: 'Nama Bunda',
          child: TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Nama panggilan'),
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Nama belum diisi' : null,
          ),
        ),
        Field(
          label: 'Email',
          child: TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(hintText: 'nama@email.com'),
            validator: _checkEmail,
          ),
        ),
        Field(
          label: 'Kata sandi',
          child: _PasswordField(
            controller: _password,
            hint: 'Minimal 8 karakter',
            isNew: true,
            validator: (v) =>
                (v ?? '').length < 8 ? 'Minimal 8 karakter' : null,
          ),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          horizontalTitleGap: 4,
          value: _agree,
          onChanged: (v) => setState(() => _agree = v ?? false),
          title: const Text(
            'Saya setuju data kesehatan bayi saya disimpan di akun ini.',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await AppStore.instance.signIn(_email.text, _password.text);
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
    } on BackendException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: PageFrame(
      title: 'Selamat datang lagi, Bunda',
      subtitle: 'Masuk untuk melihat riwayat si kecil.',
      bottom: [
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(_busy ? 'Sebentar...' : 'Masuk'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
          ),
          child: const Text('Belum punya akun? Daftar'),
        ),
      ],
      children: [
        Field(
          label: 'Email',
          child: TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(hintText: 'nama@email.com'),
            validator: _checkEmail,
          ),
        ),
        Field(
          label: 'Kata sandi',
          child: _PasswordField(
            controller: _password,
            hint: 'Kata sandi',
            isNew: false,
            validator: (v) =>
                (v ?? '').isEmpty ? 'Kata sandi belum diisi' : null,
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ResetPasswordScreen(email: _email.text.trim()),
              ),
            ),
            child: const Text('Lupa kata sandi?'),
          ),
        ),
      ],
    ),
  );
}

/// Lupa kata sandi: kirim kode ke email, lalu isi kode dan kata sandi baru.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.email = ''});
  final String email;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _sent = false;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final store = AppStore.instance;
    final ok = await trySave(
      context,
      _sent
          ? store.resetPassword(_email.text, _code.text, _password.text)
          : store.sendResetCode(_email.text),
    );
    if (!mounted) return;
    if (ok && _sent) {
      return Navigator.of(context).popUntil((r) => r.isFirst);
    }
    setState(() {
      _busy = false;
      if (ok) _sent = true;
    });
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: PageFrame(
      title: 'Buat kata sandi baru',
      subtitle: _sent
          ? 'Kalau email ini terdaftar, kodenya sudah dikirim ke '
                '${_email.text.trim()}. Cek juga folder spam.'
          : 'Kami kirim kode ke email Bunda.',
      bottom: [
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(
            _busy
                ? 'Sebentar...'
                : _sent
                ? 'Simpan dan masuk'
                : 'Kirim kode',
          ),
        ),
        if (_sent)
          TextButton(
            onPressed: _busy ? null : () => setState(() => _sent = false),
            child: const Text('Belum dapat kode? Kirim ulang'),
          ),
      ],
      children: [
        if (!_sent)
          Field(
            label: 'Email',
            child: TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(hintText: 'nama@email.com'),
              validator: _checkEmail,
            ),
          ),
        if (_sent) ...[
          Field(
            label: 'Kode dari email',
            child: TextFormField(
              controller: _code,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              decoration: const InputDecoration(hintText: 'Angka kode'),
              validator: (v) => (v ?? '').trim().length < 6
                  ? 'Isi semua angka kodenya'
                  : null,
            ),
          ),
          Field(
            label: 'Kata sandi baru',
            child: _PasswordField(
              controller: _password,
              hint: 'Minimal 8 karakter',
              isNew: true,
              validator: (v) =>
                  (v ?? '').length < 8 ? 'Minimal 8 karakter' : null,
            ),
          ),
        ],
      ],
    ),
  );
}
