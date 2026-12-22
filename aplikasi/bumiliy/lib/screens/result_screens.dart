import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/format.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'guide_screen.dart';

/// Hasil cek kamera. Sengaja tanpa kategori "aman" atau "bahaya": arti angka
/// bilirubin bergantung pada umur bayi dalam jam dan penilaian nakes.
class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.mgDl,
    required this.time,
    this.teamTools,
  });

  final double mgDl;
  final DateTime time;

  /// Tombol data latih, hanya saat mode tim dinyalakan.
  final Widget? teamTools;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    final store = AppStore.instance;
    final ok = await trySave(
      context,
      store.addExam(
        type: ExamType.camera,
        time: widget.time,
        mgDl: widget.mgDl,
      ),
    );
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    showMessage(context, 'Tersimpan di riwayat.');
    Navigator.of(context).popUntil((r) => r.isFirst);
    store.openTab(2);
  }

  @override
  Widget build(BuildContext context) {
    final baby = AppStore.watch(context).baby!;
    return PageFrame(
      close: true,
      title: 'Hasil cek',
      bottom: [
        FilledButton(
          onPressed: _busy ? null : _save,
          child: const Text('Simpan ke riwayat'),
        ),
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Foto ulang'),
        ),
      ],
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: BoxDecoration(
            color: AppColors.pinkSoft,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              const Text(
                'Perkiraan bilirubin',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFA92A5B),
                ),
              ),
              FittedBox(
                child: Text.rich(
                  TextSpan(
                    text: formatMgDl(widget.mgDl),
                    style: const TextStyle(
                      fontSize: 76,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                    children: const [
                      TextSpan(
                        text: ' mg/dL',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                '${baby.name}, umur ${formatAge(baby.ageHoursAt(widget.time))}. '
                '${formatDay(widget.time)}, ${formatTime(widget.time)}',
                textAlign: TextAlign.center,
                style: AppText.small,
              ),
              const Divider(height: 32, color: Color(0xFFEFC6D6)),
              const Text(
                'Hasil skrining awal dan bisa meleset. Pastikan dengan '
                'pemeriksaan TcB/TSB.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text('Langkah berikutnya', style: AppText.h2),
        const _NextStep(
          Icons.local_hospital_outlined,
          'Periksa TcB/TSB ke bidan atau puskesmas',
        ),
        const Divider(height: 1, color: AppColors.line),
        const _NextStep(
          Icons.favorite_border_rounded,
          'Tetap susui si kecil seperti biasa',
        ),
        const SizedBox(height: 10),
        const WarningBox(
          title: 'Segera ke fasilitas kesehatan bila',
          text:
              'bayi kuning dalam 24 jam pertama, sangat kuning, sulit '
              'dibangunkan, tidak mau menyusu, atau demam, berapa pun '
              'angkanya.',
        ),
        ?widget.teamTools,
      ],
    );
  }
}

class _NextStep extends StatelessWidget {
  const _NextStep(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Icon(icon, color: AppColors.pinkText, size: 26),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

/// Foto tidak bisa dipakai: tampilkan sebab dan cara memperbaikinya.
class RetakeScreen extends StatelessWidget {
  const RetakeScreen({super.key, required this.reasons, this.teamTools});

  /// (judul, cara memperbaiki)
  final List<(String, String)> reasons;
  final Widget? teamTools;

  @override
  Widget build(BuildContext context) => PageFrame(
    showBack: false,
    trailing: IconButton(
      tooltip: 'Tutup',
      onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
      icon: const Icon(Icons.close_rounded),
    ),
    bottom: [
      FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Foto ulang'),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const GuideScreen(review: true),
          ),
        ),
        child: const Text('Lihat panduan lagi'),
      ),
    ],
    children: [
      const Center(
        child: CircleAvatar(
          radius: 64,
          backgroundColor: AppColors.pinkSoft,
          child: Icon(
            Icons.cameraswitch_outlined,
            size: 64,
            color: AppColors.pink,
          ),
        ),
      ),
      const SizedBox(height: 20),
      const Text(
        'Fotonya perlu diulang',
        textAlign: TextAlign.center,
        style: AppText.h1,
      ),
      const SizedBox(height: 8),
      Text(
        'Perkiraan belum bisa dihitung dari foto ini. Ini bukan tanda bayi '
        'aman atau sakit.',
        textAlign: TextAlign.center,
        style: AppText.sub.copyWith(fontSize: 16),
      ),
      const SizedBox(height: 20),
      for (final (title, fix) in reasons)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.strong.copyWith(fontSize: 16)),
              Text(fix, style: AppText.sub.copyWith(fontSize: 15)),
            ],
          ),
        ),
      ?teamTools,
    ],
  );
}
