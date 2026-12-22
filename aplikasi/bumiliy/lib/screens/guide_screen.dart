import 'package:flutter/material.dart';

import '../bilicam/bilicam.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/drawings.dart';

const _steps = [
  ('Taruh kartu putih di samping kulit', 'Pakai kartu yang tidak mengilap.'),
  (
    'Dekatkan HP, sekitar 10–15 cm',
    'Kulit di kotak atas, kartu di kotak bawah.',
  ),
  ('Tahan HP sampai dua foto selesai', 'Senter menyala sendiri di foto kedua.'),
];

class GuideScreen extends StatelessWidget {
  /// [review]: dibuka dari tombol bantuan kamera, jadi cukup kembali.
  const GuideScreen({super.key, this.review = false});
  final bool review;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Siapkan sebelum foto',
    step: review ? null : 'Langkah 1 dari 2',
    bottom: [
      const WarningBox(text: 'Jangan arahkan senter ke mata bayi.'),
      const SizedBox(height: 14),
      FilledButton(
        onPressed: () => review
            ? Navigator.of(context).pop()
            : Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const BiliCamScreen()),
              ),
        child: Text(review ? 'Kembali ke kamera' : 'Buka kamera'),
      ),
    ],
    children: [
      const PhotoSetupDrawing(),
      const SizedBox(height: 20),
      for (final (i, (title, info)) in _steps.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.pinkLight,
                foregroundColor: const Color(0xFFA92A5B),
                child: Text('${i + 1}', style: AppText.strong),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.strong.copyWith(fontSize: 16)),
                    Text(info, style: AppText.small),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
