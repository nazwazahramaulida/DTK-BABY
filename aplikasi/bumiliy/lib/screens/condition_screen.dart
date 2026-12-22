import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// "Adakah yang perlu perhatian khusus?" Jawabannya mengatur isi Beranda.
class ConditionScreen extends StatefulWidget {
  const ConditionScreen({super.key, required this.baby, this.editing = false});
  final Baby baby;
  final bool editing;

  @override
  State<ConditionScreen> createState() => _ConditionScreenState();
}

class _ConditionScreenState extends State<ConditionScreen> {
  late bool _yellow = widget.baby.watchBilirubin;
  late bool _cleft = widget.baby.watchCleft;

  /// Pertama kali, "Belum ada" harus dipilih sendiri, tidak langsung tercentang.
  late bool _none = widget.editing && !_yellow && !_cleft;

  bool _busy = false;

  Future<void> _submit() async {
    if (!_yellow && !_cleft && !_none) {
      showMessage(context, 'Pilih salah satu dulu, ya.');
      return;
    }
    setState(() => _busy = true);
    final ok = await trySave(
      context,
      AppStore.instance.saveBaby(
        widget.baby.copyWith(watchBilirubin: _yellow, watchCleft: _cleft),
      ),
    );
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Adakah yang perlu perhatian khusus?',
    subtitle:
        'Setiap anak istimewa. Pilih yang sesuai, boleh lebih dari satu, '
        'supaya isi aplikasi pas untuk si kecil.',
    bottom: [
      if (!widget.editing)
        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: Text(
            'Bisa diubah kapan saja di Profil.',
            textAlign: TextAlign.center,
            style: AppText.small,
          ),
        ),
      FilledButton(
        onPressed: _busy ? null : _submit,
        child: Text(widget.editing ? 'Simpan' : 'Lanjut'),
      ),
    ],
    children: [
      _Option(
        icon: Icons.water_drop_outlined,
        title: 'Kulit atau mata tampak kuning',
        info: 'Pantau perkiraan bilirubin',
        selected: _yellow,
        onTap: () => setState(() {
          _yellow = !_yellow;
          _none = false;
        }),
      ),
      _Option(
        icon: Icons.favorite_border_rounded,
        title: 'Bibir atau langit-langit sumbing',
        info: 'Panduan menyusu dan operasi',
        selected: _cleft,
        onTap: () => setState(() {
          _cleft = !_cleft;
          _none = false;
        }),
      ),
      _Option(
        icon: Icons.import_contacts_outlined,
        title: 'Belum ada',
        info: 'Mau belajar merawat bayi dulu',
        selected: _none,
        onTap: () => setState(() {
          _none = !_none;
          if (_none) _yellow = _cleft = false;
        }),
      ),
    ],
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.title,
    required this.info,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String info;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Semantics(
      checked: selected,
      child: Material(
        color: selected ? const Color(0xFFFFF3F7) : Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: selected ? AppColors.pink : AppColors.line,
            width: 2,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, size: 30, color: AppColors.pinkText),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.h2.copyWith(fontSize: 17)),
                      Text(info, style: AppText.small),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  selected
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: 28,
                  color: selected ? AppColors.pink : AppColors.border,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
