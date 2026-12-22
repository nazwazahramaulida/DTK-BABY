import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../data/app_store.dart';
import '../data/format.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/bili_chart.dart';
import '../widgets/common.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    final baby = store.baby!;
    final exams = store.exams;
    final newestFirst = exams.reversed.toList();
    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Row(
          children: [
            const Expanded(child: Text('Riwayat', style: AppText.tabTitle)),
            TextButton.icon(
              onPressed: () => open(const DoctorSummaryScreen()),
              icon: const Icon(Icons.description_outlined, size: 20),
              label: const Text('Untuk dokter'),
            ),
          ],
        ),
        Text(
          '${baby.name}, umur ${formatAge(baby.ageHoursAt(DateTime.now()))}',
          style: AppText.sub.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 16),
        if (exams.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.pinkPale,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.show_chart_rounded,
                  size: 48,
                  color: AppColors.pinkText,
                ),
                SizedBox(height: 8),
                Text('Belum ada hasil', style: AppText.h2),
                Text(
                  'Tekan tombol Cek di bawah, atau catat hasil TcB/TSB dari '
                  'nakes.',
                  textAlign: TextAlign.center,
                  style: AppText.small,
                ),
              ],
            ),
          )
        else ...[
          Container(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(22),
            ),
            child: BiliChart(exams: exams, baby: baby),
          ),
          const SizedBox(height: 8),
          for (final e in newestFirst)
            InfoRow(
              title: e.type.label,
              info:
                  '${formatDay(e.time)} ${formatTime(e.time)}, '
                  'umur ${formatAge(baby.ageHoursAt(e.time))}'
                  '${e.note.isEmpty ? '' : '\n${e.note}'}',
              value: formatMgDl(e.mgDl),
              valueSize: 22,
              last: e == newestFirst.last,
              onDelete: () async {
                final yes = await confirm(
                  context,
                  title: 'Hapus hasil ini?',
                  text:
                      '${e.type.label} ${formatMgDl(e.mgDl)} mg/dL, '
                      '${formatDate(e.time)}. Tidak bisa dikembalikan.',
                  action: 'Hapus',
                );
                if (yes && context.mounted) {
                  await trySave(context, store.deleteExam(e.id));
                }
              },
            ),
        ],
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => open(const ExamFormScreen()),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah hasil TcB/TSB'),
        ),
      ],
    );
  }
}

/// Catat hasil TcB/TSB dari tenaga kesehatan.
class ExamFormScreen extends StatefulWidget {
  const ExamFormScreen({super.key});

  @override
  State<ExamFormScreen> createState() => _ExamFormScreenState();
}

class _ExamFormScreenState extends State<ExamFormScreen> {
  final _form = GlobalKey<FormState>();
  final _value = TextEditingController();
  final _note = TextEditingController();
  ExamType _type = ExamType.tsb;
  DateTime _time = DateTime.now();
  bool _busy = false;

  @override
  void dispose() {
    _value.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _timeError(Baby baby) {
    if (_time.isBefore(baby.birth)) return 'Sebelum bayi lahir';
    if (_time.isAfter(DateTime.now())) return 'Belum lewat jamnya';
    return null;
  }

  Future<void> _save() async {
    final store = AppStore.instance;
    if (!_form.currentState!.validate()) return;
    if (_timeError(store.baby!) != null) return;
    setState(() => _busy = true);
    final ok = await trySave(
      context,
      store.addExam(
        type: _type,
        time: _time,
        mgDl: parseDecimal(_value.text)!,
        note: _note.text,
      ),
    );
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final baby = AppStore.watch(context).baby!;
    final timeError = _timeError(baby);
    return Form(
      key: _form,
      child: PageFrame(
        title: 'Tambah hasil periksa',
        subtitle:
            'Salin dari hasil pemeriksaan bidan, puskesmas, atau rumah sakit.',
        bottom: [
          FilledButton(
            onPressed: _busy ? null : _save,
            child: const Text('Simpan hasil'),
          ),
        ],
        children: [
          Field(
            label: 'Jenis pemeriksaan',
            child: Row(
              children: [
                Expanded(
                  child: ChoiceBox(
                    label: 'TcB',
                    info: 'Alat di kulit',
                    selected: _type == ExamType.tcb,
                    onTap: () => setState(() => _type = ExamType.tcb),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceBox(
                    label: 'TSB',
                    info: 'Tes darah',
                    selected: _type == ExamType.tsb,
                    onTap: () => setState(() => _type = ExamType.tsb),
                  ),
                ),
              ],
            ),
          ),
          Field(
            label: 'Hasil (mg/dL)',
            child: TextFormField(
              controller: _value,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
              ],
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              decoration: const InputDecoration(hintText: 'Contoh: 10,4'),
              validator: (v) {
                final n = parseDecimal(v ?? '');
                return n == null || n <= 0 || n > 50
                    ? 'Isi angka antara 0 dan 50'
                    : null;
              },
            ),
          ),
          FieldRow(
            Field(
              label: 'Tanggal',
              child: PickerField(
                value: formatDate(_time),
                hint: 'Pilih',
                onTap: () async {
                  final d = await pickDate(
                    context,
                    initial: _time,
                    first: DateUtils.dateOnly(baby.birth),
                    last: DateTime.now(),
                  );
                  if (d == null || !mounted) return;
                  setState(
                    () => _time = DateTime(
                      d.year,
                      d.month,
                      d.day,
                      _time.hour,
                      _time.minute,
                    ),
                  );
                },
              ),
            ),
            Field(
              label: 'Jam',
              child: PickerField(
                value: formatTime(_time),
                hint: 'Pilih',
                error: timeError,
                onTap: () async {
                  final t = await pickTime(
                    context,
                    TimeOfDay.fromDateTime(_time),
                  );
                  if (t == null || !mounted) return;
                  setState(
                    () => _time = DateTime(
                      _time.year,
                      _time.month,
                      _time.day,
                      t.hour,
                      t.minute,
                    ),
                  );
                },
              ),
            ),
          ),
          if (timeError == null)
            Container(
              margin: const EdgeInsets.only(bottom: 18),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.pinkPale,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Umur ${baby.name} saat diperiksa: '
                '${formatAge(baby.ageHoursAt(_time))}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Field(
            label: 'Catatan (boleh kosong)',
            child: TextFormField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Misalnya: periksa di puskesmas',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu baris tabel ringkasan.
typedef SummaryRow = ({String age, String type, String value, String change});

/// Perubahan hanya dihitung antar pemeriksaan TcB/TSB. Aplikasi tidak
/// menilai naik/turun sebagai baik atau buruk.
List<SummaryRow> summaryRows(List<Exam> exams, Baby baby) {
  Exam? previous;
  final rows = <SummaryRow>[];
  for (final e in exams) {
    var change = 'perkiraan';
    if (e.type.isLab) {
      if (previous == null) {
        change = 'awal';
      } else {
        // Dibulatkan dulu supaya cocok dengan angka yang tampil.
        final diff =
            ((e.mgDl * 10).round() - (previous.mgDl * 10).round()) / 10;
        change = diff == 0
            ? 'tetap'
            : '${diff > 0 ? 'naik' : 'turun'} ${formatMgDl(diff.abs())}';
      }
      previous = e;
    }
    rows.add((
      age: formatAge(baby.ageHoursAt(e.time)),
      type: e.type.label,
      value: formatMgDl(e.mgDl),
      change: change,
    ));
  }
  return rows;
}

class DoctorSummaryScreen extends StatelessWidget {
  const DoctorSummaryScreen({super.key});

  String _details(Baby b) => [
    'Lahir ${formatDate(b.birth)}, ${formatTime(b.birth)}.',
    if (b.gestationWeeks != null) 'Usia kehamilan ${b.gestationWeeks} minggu.',
    if (b.birthWeightGram != null) 'Berat lahir ${b.birthWeightGram} gram.',
  ].join(' ');

  String _watching(Baby b) {
    final items = [
      if (b.watchBilirubin) 'bilirubin',
      if (b.watchCleft)
        b.cleftOperated ? 'sumbing (setelah operasi)' : 'sumbing',
    ];
    return items.isEmpty ? '' : 'Dipantau: ${items.join(', ')}';
  }

  String _shareText(Baby b, List<SummaryRow> rows, String note) => [
    'Ringkasan ${b.name}, umur ${formatAge(b.ageHoursAt(DateTime.now()))}',
    _details(b),
    if (_watching(b).isNotEmpty) _watching(b),
    '',
    'Bilirubin (mg/dL):',
    if (rows.isEmpty) '- belum ada hasil',
    for (final r in rows) '- ${r.age}: ${r.type} ${r.value} (${r.change})',
    if (note.isNotEmpty) ...['', 'Catatan Bunda: $note'],
    '',
    'Hasil kamera hanya perkiraan, bukan pengganti TcB/TSB.',
  ].join('\n');

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    final baby = store.baby!;
    final note = store.account!.doctorNote;
    final rows = summaryRows(store.exams, baby);

    Widget cell(String text, {bool head = false, bool right = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
          child: Text(
            text,
            textAlign: right ? TextAlign.right : TextAlign.left,
            style: head
                ? AppText.small.copyWith(fontWeight: FontWeight.w700)
                : const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        );

    return PageFrame(
      title: 'Ringkasan untuk dokter',
      subtitle: 'Tunjukkan layar ini saat kontrol.',
      bottom: [
        const Text(
          'Hasil kamera hanya perkiraan. Penilaian membaik atau tidaknya '
          'dilakukan dokter.',
          style: AppText.small,
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () => SharePlus.instance.share(
            ShareParams(text: _shareText(baby, rows, note)),
          ),
          child: const Text('Bagikan ringkasan'),
        ),
      ],
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.pinkPale,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${baby.name}, umur '
                '${formatAge(baby.ageHoursAt(DateTime.now()))}',
                style: AppText.h2,
              ),
              Text(_details(baby), style: AppText.sub.copyWith(fontSize: 15)),
              if (_watching(baby).isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _watching(baby),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFA92A5B),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('Bilirubin (mg/dL)', style: AppText.h2),
        if (rows.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Belum ada hasil.', style: AppText.small),
          )
        else
          Table(
            columnWidths: const {
              0: FlexColumnWidth(24),
              1: FlexColumnWidth(32),
              2: FlexColumnWidth(18),
              3: FlexColumnWidth(28),
            },
            border: const TableBorder(
              horizontalInside: BorderSide(color: AppColors.line),
              bottom: BorderSide(color: AppColors.line),
            ),
            children: [
              TableRow(
                children: [
                  cell('Umur', head: true),
                  cell('Jenis', head: true),
                  cell('Hasil', head: true, right: true),
                  cell('Perubahan', head: true, right: true),
                ],
              ),
              for (final r in rows)
                TableRow(
                  children: [
                    cell(r.age),
                    cell(r.type),
                    cell(r.value, right: true),
                    cell(r.change, right: true),
                  ],
                ),
            ],
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(child: Text('Catatan Bunda', style: AppText.h2)),
            TextButton(
              onPressed: () async {
                final text = await askText(
                  context,
                  title: 'Catatan untuk dokter',
                  initial: note,
                  hint: 'Misalnya: menyusu sebentar-sebentar',
                  maxLines: 4,
                );
                if (text != null && context.mounted) {
                  await trySave(context, store.saveDoctorNote(text));
                }
              },
              child: Text(note.isEmpty ? 'Tulis' : 'Ubah'),
            ),
          ],
        ),
        Text(
          note.isEmpty ? 'Belum ada catatan.' : note,
          style: note.isEmpty
              ? AppText.small
              : const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
