import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'education_screens.dart';

// Isi umum dari panduan rumah sakit; perlu diperiksa dosen atau nakes.
const _before = [
  (
    'Menyusu dengan posisi tegak',
    'Topang kepala bayi supaya susu tidak naik ke hidung.',
  ),
  (
    'Tanyakan botol khusus',
    'Bayi dengan celah langit-langit biasanya sulit mengisap.',
  ),
  ('Pantau berat badan', 'Timbang rutin untuk memastikan asupannya cukup.'),
  (
    'Catat pertanyaan untuk dokter',
    'Misalnya jadwal operasi dan persiapannya.',
  ),
];

// Sengaja berupa pertanyaan, bukan instruksi. Paket edukasi menahan materi
// "Perawatan Setelah Operasi" (ART-C12) sampai ada protokol klinis.
const _after = [
  ('Merawat luka', 'Bagaimana membersihkannya, dan boleh kena air atau tidak?'),
  ('Makan dan minum', 'Kapan boleh menyusu lagi, dan memakai alat apa?'),
  ('Obat', 'Apa saja, berapa takarannya, dan sampai kapan?'),
  ('Menjaga tangan bayi', 'Apakah perlu pelindung lengan? Minta dicontohkan.'),
  ('Kontrol berikutnya', 'Kapan, dan ke mana menelepon kalau khawatir?'),
];

const _emergency = ' Sesak atau bibir kebiruan: segera ke IGD.';

class CleftCareScreen extends StatefulWidget {
  const CleftCareScreen({super.key});

  @override
  State<CleftCareScreen> createState() => _CleftCareScreenState();
}

class _CleftCareScreenState extends State<CleftCareScreen> {
  late bool _showAfter = AppStore.instance.baby!.cleftOperated;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    final baby = store.baby!;
    final tips = _showAfter ? _after : _before;
    return PageFrame(
      title: 'Perawatan sumbing',
      bottom: const [
        Text(
          'Tiap anak bisa berbeda. Ikuti petunjuk dokter bedah si kecil lebih '
          'dulu.',
          textAlign: TextAlign.center,
          style: AppText.small,
        ),
      ],
      children: [
        TwoTabs(
          left: 'Sebelum operasi',
          right: 'Setelah operasi',
          showRight: _showAfter,
          onChanged: (v) => setState(() => _showAfter = v),
        ),
        const SizedBox(height: 16),
        if (_showAfter)
          const Text('Tanyakan sebelum pulang', style: AppText.h2),
        for (final (title, text) in tips)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.strong.copyWith(fontSize: 16)),
                Text(text, style: AppText.sub.copyWith(fontSize: 15)),
              ],
            ),
          ),
        const SizedBox(height: 16),
        WarningBox(
          title: 'Hubungi dokter bila',
          text: _showAfter
              ? 'demam, luka makin merah, berdarah, atau terbuka, nyeri tidak '
                    'reda, sulit minum, atau popok kering 8 jam.$_emergency'
              : 'bayi sulit menyusu, popok jarang basah, berat tidak naik, '
                    'atau tampak makin kuning.$_emergency',
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => openCleftLessons(context),
          icon: const Icon(Icons.play_circle_outline_rounded),
          label: const Text('Artikel dan video sumbing'),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: baby.cleftOperated,
          onChanged: (v) async {
            final ok = await trySave(
              context,
              store.saveBaby(baby.copyWith(cleftOperated: v)),
            );
            if (ok && mounted) setState(() => _showAfter = v);
          },
          title: const Text(
            'Si kecil sudah dioperasi',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
