import 'package:flutter/material.dart';

import '../data/backend.dart';
import '../theme.dart';

/// Kerangka layar: tombol kembali, isi yang bisa digulir, tombol di bawah.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.children,
    this.title,
    this.subtitle,
    this.step,
    this.trailing,
    this.close = false,
    this.showBack = true,
    this.bottom = const [],
  });

  final String? title;
  final String? subtitle;

  /// Misalnya "Langkah 1 dari 2".
  final String? step;
  final Widget? trailing;

  /// Pakai ikon silang di kanan, bukan panah kembali.
  final bool close;
  final bool showBack;
  final List<Widget> children;
  final List<Widget> bottom;

  @override
  Widget build(BuildContext context) {
    void back() => Navigator.of(context).maybePop();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    if (showBack && !close)
                      IconButton(
                        onPressed: back,
                        tooltip: 'Kembali',
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      ),
                    const Spacer(),
                    if (step != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Text(step!, style: AppText.small),
                      ),
                    ?trailing,
                    if (close)
                      IconButton(
                        onPressed: back,
                        tooltip: 'Tutup',
                        icon: const Icon(Icons.close_rounded),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  if (title != null)
                    Semantics(
                      header: true,
                      child: Text(title!, style: AppText.h1),
                    ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        subtitle!,
                        style: AppText.sub.copyWith(fontSize: 16),
                      ),
                    ),
                  if (title != null) const SizedBox(height: 20),
                  ...children,
                ],
              ),
            ),
            if (bottom.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: bottom,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Label di atas kolom isian.
class Field extends StatelessWidget {
  const Field({super.key, required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.strong.copyWith(fontSize: 16)),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

/// Dua kolom isian berdampingan.
class FieldRow extends StatelessWidget {
  const FieldRow(this.left, this.right, {super.key});
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: left),
      const SizedBox(width: 10),
      Expanded(child: right),
    ],
  );
}

/// Kolom yang membuka pemilih tanggal atau jam.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.value,
    required this.hint,
    required this.onTap,
    this.error,
  });

  final String? value;
  final String hint;
  final VoidCallback onTap;
  final String? error;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(hintText: hint, errorText: error),
        child: value == null
            ? null
            : Text(
                value!,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    ),
  );
}

/// Pilihan satu dari dua (misalnya TcB/TSB).
class ChoiceBox extends StatelessWidget {
  const ChoiceBox({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.info,
  });

  final String label;
  final String? info;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? const Color(0xFFFFF3F7) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? AppColors.pink : AppColors.line,
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: AppText.strong.copyWith(fontSize: 16)),
              if (info != null) Text(info!, style: AppText.small),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Dua pilihan berdampingan.
class TwoTabs extends StatelessWidget {
  const TwoTabs({
    super.key,
    required this.left,
    required this.right,
    required this.showRight,
    required this.onChanged,
  });
  final String left;
  final String right;
  final bool showRight;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.pinkSoft,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        for (final isRight in const [false, true])
          Expanded(
            child: Semantics(
              button: true,
              selected: showRight == isRight,
              child: Material(
                color: showRight == isRight
                    ? AppColors.pink
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(13),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onChanged(isRight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Text(
                      isRight ? right : left,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: showRight == isRight
                            ? Colors.white
                            : const Color(0xFF8E1F4A),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Kotak kuning untuk hal yang perlu diwaspadai.
class WarningBox extends StatelessWidget {
  const WarningBox({super.key, this.title, required this.text, this.onTap});
  final String? title;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.warnBg,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.warnIcon,
              size: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DefaultTextStyle.merge(
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.warnText,
                  fontWeight: FontWeight.w600,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null) Text(title!, style: AppText.strong),
                    Text(text),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Baris dengan garis bawah: judul, keterangan, dan nilai di kanan.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.title,
    required this.info,
    this.value,
    this.valueSize = 16,
    this.last = false,
    this.onDelete,
  });

  final String title;
  final String info;
  final String? value;
  final double valueSize;
  final bool last;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      border: last
          ? null
          : const Border(bottom: BorderSide(color: AppColors.line)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.strong.copyWith(fontSize: 15)),
              if (info.isNotEmpty) Text(info, style: AppText.small),
            ],
          ),
        ),
        if (value != null)
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              value!,
              style: TextStyle(
                fontSize: valueSize,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        if (onDelete != null)
          IconButton(
            onPressed: onDelete,
            tooltip: 'Hapus $title',
            color: AppColors.muted,
            icon: const Icon(Icons.delete_outline_rounded, size: 22),
          ),
      ],
    ),
  );
}

/// Jalankan penyimpanan. Kalau gagal (misalnya tanpa internet), tampilkan
/// pesannya dan kembalikan false, supaya layar tidak ditutup.
Future<bool> trySave(BuildContext context, Future<void> job) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await job;
    return true;
  } on BackendException catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(e.message)));
    return false;
  }
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title, style: AppText.h2),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return answer ?? false;
}

/// Kotak kecil berisi satu kolom teks. null kalau dibatalkan.
Future<String?> askText(
  BuildContext context, {
  required String title,
  String initial = '',
  String hint = '',
  int maxLines = 1,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(
    title: title,
    initial: initial,
    hint: hint,
    maxLines: maxLines,
  ),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.initial,
    required this.hint,
    required this.maxLines,
  });
  final String title;
  final String initial;
  final String hint;
  final int maxLines;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title, style: AppText.h2),
    content: TextField(
      controller: _text,
      autofocus: true,
      maxLines: widget.maxLines,
      decoration: InputDecoration(hintText: widget.hint),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, _text.text),
        child: const Text('Simpan'),
      ),
    ],
  );
}

Future<DateTime?> pickDate(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) {
  final start = initial.isBefore(first)
      ? first
      : (initial.isAfter(last) ? last : initial);
  return showDatePicker(
    context: context,
    initialDate: start,
    firstDate: first,
    lastDate: last,
  );
}

Future<TimeOfDay?> pickTime(BuildContext context, TimeOfDay? initial) =>
    showTimePicker(
      context: context,
      initialTime: initial ?? TimeOfDay.now(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
