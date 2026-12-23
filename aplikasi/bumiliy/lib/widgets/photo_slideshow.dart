import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Foto Beranda yang bergerak pelan dan berganti sendiri.
///
/// Memakai semua foto di assets/images/ yang namanya diawali "beranda",
/// urut nama. Untuk menambah foto, taruh saja di folder itu, misalnya
/// beranda_3.jpg. Pakai foto mendatar yang bebas dipakai (Pexels/Unsplash).
class PhotoSlideshow extends StatefulWidget {
  const PhotoSlideshow({super.key, required this.height});
  final double height;

  @override
  State<PhotoSlideshow> createState() => _PhotoSlideshowState();
}

class _PhotoSlideshowState extends State<PhotoSlideshow>
    with SingleTickerProviderStateMixin {
  static const _perPhoto = Duration(seconds: 5);

  /// Porsi waktu tiap foto yang dipakai untuk berganti.
  static const _fade = 0.2;

  late final _clock = AnimationController(vsync: this);
  List<String> _photos = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    if (!mounted) return;
    setState(() {
      _photos =
          manifest
              .listAssets()
              .where((a) => a.startsWith('assets/images/beranda'))
              .toList()
            ..sort();
      _clock.duration = _perPhoto * (_photos.isEmpty ? 1 : _photos.length);
    });
    _run();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  /// Diam kalau Bunda mematikan animasi di pengaturan HP.
  void _run() {
    if (_photos.isEmpty) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  Widget _photo(int index, double progress) => Transform.scale(
    scale: 1 + 0.1 * progress,
    // Bergantian mendekat ke kanan dan ke kiri.
    alignment: Alignment(index.isEven ? 0.6 : -0.6, 0),
    child: Image.asset(
      _photos[index],
      fit: BoxFit.cover,
      cacheWidth: 1080,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    ),
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    height: widget.height,
    child: ClipRect(
      child: _photos.isEmpty
          ? const SizedBox.expand()
          : AnimatedBuilder(
              animation: _clock,
              builder: (context, _) {
                final count = _photos.length;
                final time = _clock.value * count;
                final now = time.floor() % count;
                final part = time - time.floor();
                // Foto berikutnya mulai muncul sebelum foto ini selesai.
                final next = ((part - (1 - _fade)) / _fade).clamp(0.0, 1.0);
                const length = 1 + _fade;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    _photo(now, (part + _fade) / length),
                    if (next > 0 && count > 1)
                      Opacity(
                        opacity: next,
                        child: _photo(
                          (now + 1) % count,
                          (part - (1 - _fade)) / length,
                        ),
                      ),
                  ],
                );
              },
            ),
    ),
  );
}
