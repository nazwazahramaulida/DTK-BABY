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
            onPressed: () => showMessage(
              context,
              'Reset kata sandi baru bisa setelah database online dipasang.',
            ),
            child: const Text('Lupa kata sandi?'),
          ),
        ),
      ],
    ),
  );
}
