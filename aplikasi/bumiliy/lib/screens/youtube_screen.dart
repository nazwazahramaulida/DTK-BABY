import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/app_store.dart';
import '../data/youtube_videos.dart';
import '../theme.dart';
import '../widgets/common.dart';

void openYoutubeScreen(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const YoutubeScreen()));

/// Buka di aplikasi YouTube, atau di browser kalau tidak ada.
Future<void> _open(BuildContext context, YoutubeVideo video) async {
  var ok = false;
  try {
    ok = await launchUrl(video.link, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Pesannya ditampilkan di bawah.
  }
  if (!ok && context.mounted) {
    showMessage(context, 'YouTube tidak bisa dibuka di HP ini.');
  }
}

/// Bagian di Beranda: dua video yang sesuai kondisi si kecil.
class YoutubeSection extends StatelessWidget {
  const YoutubeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final baby = AppStore.watch(context).baby!;
    final videos = videosFor(
      bilirubin: baby.watchBilirubin,
      cleft: baby.watchCleft,
    );
    if (videos.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: Text('Tonton di YouTube', style: AppText.h2)),
            TextButton(
              onPressed: () => openYoutubeScreen(context),
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        for (final v in videos.take(2)) YoutubeTile(video: v),
      ],
    );
  }
}

class YoutubeScreen extends StatelessWidget {
  const YoutubeScreen({super.key});

  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Video YouTube',
    subtitle: 'Dari dokter, rumah sakit, dan kampus. Butuh internet.',
    children: [
      for (final (title, videos) in [
        ('Bayi kuning', videosFor(bilirubin: true, cleft: false)),
        ('Bibir sumbing', videosFor(bilirubin: false, cleft: true)),
        ('Ingin tahu lebih dalam', youtubeVideos.where((v) => v.advanced)),
      ]) ...[
        Text(title, style: AppText.h2),
        for (final v in videos) YoutubeTile(video: v),
        const SizedBox(height: 20),
      ],
      const Text(
        'Video dibuat oleh kanal masing-masing, bukan oleh aplikasi ini. '
        'Untuk kondisi si kecil, tanyakan ke tenaga kesehatan.',
        style: AppText.small,
      ),
    ],
  );
}

class YoutubeTile extends StatelessWidget {
  const YoutubeTile({super.key, required this.video});
  final YoutubeVideo video;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => _open(context, video),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 120,
              height: 68,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: AppColors.pinkSoft),
                  Image.network(
                    video.thumbnail,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                  const Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.pink,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(5),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(video.channel, style: AppText.small),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.open_in_new_rounded,
            color: AppColors.muted,
            size: 20,
          ),
        ],
      ),
    ),
  );
}
