import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/backend.dart';
import '../data/format.dart';
import '../theme.dart';
import '../widgets/common.dart';

Future<void> showVisitForm(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.white,
  builder: (_) => const _VisitForm(),
);

class _VisitForm extends StatefulWidget {
  const _VisitForm();

  @override
  State<_VisitForm> createState() => _VisitFormState();
}

class _VisitFormState extends State<_VisitForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _place = TextEditingController();
  DateTime? _date;
  bool _checked = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _checked = true);
    if (!_form.currentState!.validate() || _date == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AppStore.instance.addVisit(_title.text, _place.text, _date!);
      if (mounted) Navigator.of(context).pop();
    } on BackendException catch (e) {
      // Pesan bawah layar tertutup lembar ini, jadi ditulis di dalamnya.
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Tambah jadwal kontrol', style: AppText.tabTitle),
                const SizedBox(height: 18),
                Field(
                  label: 'Kegiatan',
                  child: TextFormField(
                    controller: _title,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Misalnya: timbang berat badan',
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Belum diisi' : null,
                  ),
                ),
                Field(
                  label: 'Tempat (boleh kosong)',
                  child: TextFormField(
                    controller: _place,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Misalnya: puskesmas',
                    ),
                  ),
                ),
                Field(
                  label: 'Tanggal',
                  child: PickerField(
                    value: _date == null ? null : formatDate(_date!),
                    hint: 'Pilih tanggal',
                    error: _checked && _date == null ? 'Belum diisi' : null,
                    onTap: () async {
                      final picked = await pickDate(
                        context,
                        initial: _date ?? now,
                        first: now,
                        last: DateTime(now.year + 3),
                      );
                      if (picked != null && mounted) {
                        setState(() => _date = picked);
                      }
                    },
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      style: AppText.small.copyWith(color: AppColors.error),
                    ),
                  ),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  child: const Text('Simpan jadwal'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
