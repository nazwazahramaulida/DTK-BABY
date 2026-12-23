import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/format.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/photo_slideshow.dart';
import 'cleft_care_screen.dart';
import 'education_screens.dart';
import 'shell.dart';
import 'visit_form.dart';
import 'youtube_screen.dart';

/// Isi Beranda mengikuti perhatian khusus yang dipilih Bunda.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    final account = store.account!;
    final baby = account.baby!;
    final exams = store.exams;
    final age = formatAge(baby.ageHoursAt(DateTime.now()));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Halo, ${account.name}', style: AppText.tabTitle),
                  Text(
                    '${baby.name}, umur $age',
                    style: AppText.sub.copyWith(fontSize: 15),
                  ),
                ],
              ),
            ),
            IconButton.filled(
              onPressed: () => store.openTab(3),
              tooltip: 'Buka profil',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.pinkSoft,
                foregroundColor: AppColors.pinkText,
                fixedSize: const Size.square(48),
              ),
              icon: const Icon(Icons.person_outline_rounded),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (baby.watchCleft) ...[
          _MainCard(
            overline: baby.cleftOperated
                ? 'Tahap sekarang: setelah operasi'
                : 'Tahap sekarang: sebelum operasi',
            title: 'Perawatan sumbing',
            text: 'Cara menyusui, persiapan operasi, dan yang perlu ditanyakan ke dokter.',
            button: 'Buka panduan',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const CleftCareScreen()),
            ),
          ),
          const SizedBox(height: 16),
          const _CheckRow(),
        ] else
          _MainCard(
            title: 'Cek Bilirubin',
            text:
                'Foto kulit si kecil, lalu lihat perkiraan kadar bilirubinnya.',
            button: 'Mulai cek',
            onTap: () => Shell.openCheck(context),
          ),
        if (exams.isNotEmpty) ...[
          const SizedBox(height: 16),
          _LastResult(exam: exams.last),
        ],
        if (baby.watchCleft) ...[
          const SizedBox(height: 16),
          const _Visits(),
        ] else ...[
          const SizedBox(height: 16),
          WarningBox(
            title: 'Kapan harus ke nakes?',
            text: 'Kenali tanda bahaya pada bayi kuning',
            onTap: () => openLesson(context, Lessons.dangerSigns),
          ),
        ],
        const SizedBox(height: 12),
        const _Reading(),
        const SizedBox(height: 16),
        const YoutubeSection(),
      ],
    );
  }
}

class _MainCard extends StatelessWidget {
  const _MainCard({
    required this.title,
    required this.text,
    required this.button,
    required this.onTap,
    this.overline,
  });

  final String? overline;
  final String title;
  final String text;
  final String button;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.pink,
      borderRadius: BorderRadius.circular(24),
    ),
    child: DefaultTextStyle.merge(
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PhotoSlideshow(height: 180),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (overline != null) Text(overline!),
                Text(title, style: AppText.h1.copyWith(fontSize: 24)),
                const SizedBox(height: 4),
                Text(text),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFA92A5B),
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(button),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Kartu putih bergaris yang bisa ditekan.
class _TapCard extends StatelessWidget {
  const _TapCard({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: AppColors.line),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: child,
      ),
    ),
  );
}

class _CheckRow extends StatelessWidget {
  const _CheckRow();

  @override
  Widget build(BuildContext context) => _TapCard(
    onTap: () => Shell.openCheck(context),
    child: Row(
      children: [
        const Icon(
          Icons.photo_camera_outlined,
          color: AppColors.pinkText,
          size: 30,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cek Bilirubin', style: AppText.h2.copyWith(fontSize: 17)),
              const Text(
                'Kurang menyusu bisa membuat bayi lebih kuning',
                style: AppText.small,
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
      ],
    ),
  );
}

class _LastResult extends StatelessWidget {
  const _LastResult({required this.exam});
  final Exam exam;

  @override
  Widget build(BuildContext context) => _TapCard(
    onTap: () => AppStore.instance.openTab(2),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hasil terakhir, ${formatDay(exam.time)} '
                '${formatTime(exam.time)}',
                style: AppText.small,
              ),
              Text.rich(
                TextSpan(
                  text: formatMgDl(exam.mgDl),
                  style: AppText.h1.copyWith(fontSize: 24),
                  children: const [
                    TextSpan(
                      text: ' mg/dL',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.pinkSoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            exam.type.label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFFA92A5B),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Visits extends StatelessWidget {
  const _Visits();

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final visits = [
      for (final v in store.visits)
        if (!v.date.isBefore(today)) v,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: Text('Jadwal kontrol', style: AppText.h2)),
            TextButton(
              onPressed: () => showVisitForm(context),
              child: const Text('Tambah'),
            ),
          ],
        ),
        if (visits.isEmpty)
          const Text(
            'Belum ada jadwal. Tambahkan jadwal timbang atau konsultasi.',
            style: AppText.small,
          ),
        for (final v in visits)
          InfoRow(
            title: v.title,
            info: v.place,
            value: formatDay(v.date),
            last: v == visits.last,
            onDelete: () async {
              final yes = await confirm(
                context,
                title: 'Hapus jadwal?',
                text: '${v.title}, ${formatDate(v.date)}',
                action: 'Hapus',
              );
              if (yes && context.mounted) {
                await trySave(context, store.deleteVisit(v.id));
              }
            },
          ),
      ],
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading();

  @override
  Widget build(BuildContext context) {
    final cleft = AppStore.watch(context).baby!.watchCleft;
    final picks = cleft
        ? const [Lessons.cleftFeeding, Lessons.aboutCleft]
        : const [Lessons.aboutBilirubin, Lessons.whyYellow];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Bacaan untuk Bunda', style: AppText.h2),
            ),
            TextButton(
              onPressed: () => AppStore.instance.openTab(1),
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final id in picks) ...[
                if (id != picks.first) const SizedBox(width: 12),
                Expanded(
                  child: _LessonCard(
                    key: ValueKey(id),
                    id: id,
                    photo: _photos[id]!,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Gambar dari paket edukasi: foto buatan AI (bukan pasien) dan sampul video.
const _nurse =
    'assets/education/illustrations/PHOTO-002_healthcare_worker_newborn.png';
const _photos = {
  Lessons.aboutBilirubin:
      'assets/education/videos/VTOP-B10/VTOP-B10.poster.jpg',
  Lessons.whyYellow: 'assets/education/videos/VTOP-B03/VTOP-B03.poster.jpg',
  Lessons.cleftFeeding: 'assets/education/videos/VTOP-C04/VTOP-C04.poster.jpg',
  Lessons.aboutCleft: _nurse,
};

class _LessonCard extends StatefulWidget {
  const _LessonCard({super.key, required this.id, required this.photo});
  final String id;
  final String photo;

  @override
  State<_LessonCard> createState() => _LessonCardState();
}

class _LessonCardState extends State<_LessonCard> {
  late final _entry = findLesson(widget.id);

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.pinkPale,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => openLesson(context, widget.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            widget.photo,
            package: 'bumiliy_education',
            height: 100,
            width: double.infinity,
            fit: BoxFit.cover,
            // Sampul video tegak: ambil bagian di bawah judulnya.
            alignment: const Alignment(0, 0.25),
            cacheWidth: 640,
            excludeFromSemantics: true,
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: FutureBuilder(
              future: _entry,
              builder: (context, snap) => Text(
                snap.data?.title ?? '',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
