// Form untuk memasangkan fitur foto dengan hasil TcB/TSB.
import 'package:flutter/material.dart';

import '../processing/sample_csv.dart';

/// Mengembalikan satu baris CSV, atau null kalau dibatalkan.
class SampleDialog extends StatefulWidget {
  const SampleDialog({super.key, required this.features});
  final Map<String, double> features;

  @override
  State<SampleDialog> createState() => _SampleDialogState();
}

class _SampleDialogState extends State<SampleDialog> {
  final _form = GlobalKey<FormState>();
  final _babyId = TextEditingController();
  final _age = TextEditingController();
  final _device = TextEditingController();
  final _value = TextEditingController();
  String _method = 'TSB';
  bool _consent = false;

  double? get _mgDl => double.tryParse(_value.text.replaceAll(',', '.'));

  @override
  void dispose() {
    _babyId.dispose();
    _age.dispose();
    _device.dispose();
    _value.dispose();
    super.dispose();
  }

  Widget _field(
    TextEditingController c,
    String label,
    String? Function(String) check, {
    TextInputType? keyboard,
  }) {
    return TextFormField(
      controller: c,
      keyboardType: keyboard,
      decoration: InputDecoration(labelText: label),
      validator: (v) => check((v ?? '').trim()),
    );
  }

  void _save() {
    if (!_form.currentState!.validate() || !_consent) return;
    Navigator.pop(
      context,
      csvRow(
        time: DateTime.now(),
        babyId: _babyId.text,
        ageHours: int.parse(_age.text.trim()),
        device: _device.text,
        method: _method,
        referenceMgDl: _mgDl!,
        features: widget.features,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Simpan data latih'),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(
                _babyId,
                'Kode bayi (bukan nama)',
                (v) => v.isEmpty ? 'Wajib diisi' : null,
              ),
              _field(_age, 'Umur (jam)', (v) {
                final n = int.tryParse(v);
                return n == null || n < 0 || n > 1000 ? 'Tidak valid' : null;
              }, keyboard: TextInputType.number),
              _field(
                _device,
                'Tipe HP',
                (v) => v.isEmpty ? 'Wajib diisi' : null,
              ),
              _field(
                _value,
                'Hasil alat (mg/dL)',
                (_) {
                  final n = _mgDl;
                  return n == null || n <= 0 || n > 50 ? 'Tidak valid' : null;
                },
                keyboard: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'TSB', label: Text('TSB')),
                  ButtonSegment(value: 'TcB', label: Text('TcB')),
                ],
                selected: {_method},
                onSelectionChanged: (s) => setState(() => _method = s.first),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _consent,
                onChanged: (v) => setState(() => _consent = v ?? false),
                title: const Text('Orang tua sudah menyetujui'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _consent ? _save : null,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
