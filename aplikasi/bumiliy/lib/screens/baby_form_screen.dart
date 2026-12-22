import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';
import '../data/format.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import 'condition_screen.dart';

/// Isi data bayi pertama kali, atau ubah dari Profil.
class BabyFormScreen extends StatefulWidget {
  const BabyFormScreen({super.key, this.existing});
  final Baby? existing;

  @override
  State<BabyFormScreen> createState() => _BabyFormScreenState();
}

class _BabyFormScreenState extends State<BabyFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _old = widget.existing;
  late final _name = TextEditingController(text: _old?.name);
  late final _weeks = TextEditingController(
    text: _old?.gestationWeeks?.toString(),
  );
  late final _weight = TextEditingController(
    text: _old?.birthWeightGram?.toString(),
  );
  late DateTime? _date = _old?.birth;
  late TimeOfDay? _time = _old == null
      ? null
      : TimeOfDay.fromDateTime(_old.birth);
  late String _gender = _old?.gender ?? 'Perempuan';
  bool _checked = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _weeks.dispose();
    _weight.dispose();
    super.dispose();
  }

  DateTime? get _birth {
    final d = _date, t = _time;
    if (d == null || t == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  String? get _dateError => _checked && _date == null ? 'Belum diisi' : null;

  String? get _timeError {
    if (!_checked) return null;
    if (_time == null) return 'Belum diisi';
    final birth = _birth;
    if (birth != null && birth.isAfter(DateTime.now())) {
      return 'Belum lewat jamnya';
    }
    return null;
  }

  /// Boleh kosong, tapi kalau diisi harus masuk akal.
  String? _range(String? text, int min, int max) {
    if ((text ?? '').trim().isEmpty) return null;
    final n = int.tryParse(text!.trim());
    return n == null || n < min || n > max ? 'Isi $min–$max' : null;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await pickDate(
      context,
      initial: _date ?? now,
      first: DateTime(now.year - 5),
      last: now,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await pickTime(context, _time);
    if (picked != null && mounted) setState(() => _time = picked);
  }

  Future<void> _submit() async {
    setState(() => _checked = true);
    final valid = _form.currentState!.validate();
    if (!valid || _dateError != null || _timeError != null) return;
    final baby = Baby(
      name: _name.text.trim(),
      birth: _birth!,
      gender: _gender,
      gestationWeeks: int.tryParse(_weeks.text.trim()),
      birthWeightGram: int.tryParse(_weight.text.trim()),
      watchBilirubin: _old?.watchBilirubin ?? false,
      watchCleft: _old?.watchCleft ?? false,
      cleftOperated: _old?.cleftOperated ?? false,
    );
    if (_old == null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ConditionScreen(baby: baby)),
      );
    } else {
      setState(() => _busy = true);
      final ok = await trySave(context, AppStore.instance.saveBaby(baby));
      if (!mounted) return;
      if (!ok) return setState(() => _busy = false);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return Form(
      key: _form,
      child: PageFrame(
        showBack: _old != null,
        trailing: _old == null
            ? TextButton(
                onPressed: AppStore.instance.signOut,
                child: const Text('Keluar akun'),
              )
            : null,
        title: 'Data si kecil',
        subtitle: 'Kondisi tiap bayi berbeda, jadi isi sesuai buku KIA.',
        bottom: [
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(_old == null ? 'Lanjut' : 'Simpan'),
          ),
        ],
        children: [
          Field(
            label: 'Nama bayi',
            child: TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Nama atau panggilan',
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Nama belum diisi' : null,
            ),
          ),
          FieldRow(
            Field(
              label: 'Tanggal lahir',
              child: PickerField(
                value: _date == null ? null : formatDate(_date!),
                hint: 'Pilih',
                error: _dateError,
                onTap: _pickDate,
              ),
            ),
            Field(
              label: 'Jam lahir',
              child: PickerField(
                value: _time == null
                    ? null
                    : formatHour(_time!.hour, _time!.minute),
                hint: 'Pilih',
                error: _timeError,
                onTap: _pickTime,
              ),
            ),
          ),
          FieldRow(
            Field(
              label: 'Usia kehamilan',
              child: TextFormField(
                controller: _weeks,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                decoration: const InputDecoration(hintText: 'Minggu'),
                validator: (v) => _range(v, 22, 44),
              ),
            ),
            Field(
              label: 'Berat lahir',
              child: TextFormField(
                controller: _weight,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                decoration: const InputDecoration(hintText: 'Gram'),
                validator: (v) => _range(v, 300, 7000),
              ),
            ),
          ),
          Field(
            label: 'Jenis kelamin',
            child: Row(
              children: [
                for (final g in const ['Perempuan', 'Laki-laki']) ...[
                  if (g == 'Laki-laki') const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceBox(
                      label: g,
                      selected: _gender == g,
                      onTap: () => setState(() => _gender = g),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
