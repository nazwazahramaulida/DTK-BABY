import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_store.dart';
import '../../screens/guide_screen.dart';
import '../../screens/result_screens.dart';
import '../../theme.dart';
import '../processing/analyzer.dart';
import '../processing/bilirubin_estimator.dart';
import '../processing/feature_extractor.dart';
import '../processing/quality_gate.dart';
import '../services/camera_service.dart';
import '../services/model_loader.dart';
import '../services/sample_store.dart';
import 'retake_reasons.dart';
import 'sample_dialog.dart';

enum _Phase { starting, ready, working, error }

class BiliCamScreen extends StatefulWidget {
  const BiliCamScreen({super.key});

  @override
  State<BiliCamScreen> createState() => _BiliCamScreenState();
}

class _BiliCamScreenState extends State<BiliCamScreen>
    with WidgetsBindingObserver {
  final _service = CameraService();
  final _samples = SampleStore();
  late final Future<LinearBiliModel?> _model = loadModel();

  _Phase _phase = _Phase.starting;
  String _status = '';
  String _errorText = '';
  bool _suspended = false;

  /// Naik setiap kamera dilepas, supaya proses lama tidak menimpa layar.
  int _session = 0;

  @override
  void initState() {
    super.initState();
    // Kotak panduan dihitung untuk posisi tegak.
    unawaited(
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
    );
    WidgetsBinding.instance.addObserver(this);
    unawaited(_start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_service.dispose()); // mematikan senter lalu melepas kamera
    unawaited(SystemChrome.setPreferredOrientations([]));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_suspended) {
        _suspended = false;
        unawaited(_start());
      }
      return;
    }
    // Dialog izin kamera juga memicu inactive; abaikan kalau belum siap.
    if (_service.controller == null) return;
    _suspended = true;
    _session++;
    unawaited(_service.dispose());
    setState(() => _phase = _Phase.starting);
  }

  String _describe(Object e) {
    if (e is CameraException) {
      return e.code.toLowerCase().contains('access')
          ? 'Izin kamera belum diberikan. Buka Pengaturan HP, lalu izinkan '
                'kamera untuk aplikasi ini.'
          : 'Kamera tidak bisa dibuka. Tutup aplikasi lain yang memakai '
                'kamera, lalu coba lagi.';
    }
    debugPrint('Cek kamera gagal: $e');
    return 'Terjadi kesalahan saat memproses foto. Coba lagi.';
  }

  Future<void> _start() async {
    setState(() => _phase = _Phase.starting);
    try {
      await _service.initialize();
      if (!mounted) {
        // Layar sudah ditutup saat kamera masih dibuka.
        await _service.dispose();
        return;
      }
      setState(() => _phase = _Phase.ready);
    } catch (e) {
      if (mounted) _fail(_describe(e));
    }
  }

  void _fail(String text) => setState(() {
    _phase = _Phase.error;
    _errorText = text;
  });

  void _retry() {
    if (_service.controller == null) {
      unawaited(_start());
    } else {
      setState(() => _phase = _Phase.ready);
    }
  }

  void _step(String text) => setState(() => _status = text);

  Future<void> _run() async {
    final session = _session;
    bool stale() => !mounted || session != _session;
    Widget? next;
    setState(() {
      _phase = _Phase.working;
      _status = 'Menyiapkan cahaya dan fokus...';
    });

    try {
      final model = await _model;
      final team = await _samples.teamMode();
      final lock = await _service.lockExposureAndFocus();
      if (stale()) return;
      if (!lock.isReady) {
        _fail(
          lock.torchOn
              ? 'Kamera HP ini tidak bisa mengunci cahaya, jadi hasilnya '
                    'tidak bisa dihitung.'
              : 'Senter HP ini tidak bisa menyala. Senter dibutuhkan untuk '
                    'cek bilirubin.',
        );
        return;
      }
      // Kalau fotonya belum pas, coba lagi sendiri sebelum meminta Bunda
      // mengulang dari awal.
      for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
        _step(
          attempt == 1
              ? 'Mengambil 2 foto, tahan HP...'
              : 'Belum pas, dicoba lagi ($attempt dari $_maxAttempts). '
                    'Tahan HP...',
        );
        final screen = await _attempt(model, team, stale);
        if (screen == null) return; // dibatalkan, atau pesan sudah tampil
        next = screen;
        if (screen is ResultScreen) break;
      }
    } catch (e) {
      if (!stale()) _fail(_describe(e));
    } finally {
      await _service.unlockExposureAndFocus();
    }

    if (next == null || !mounted || stale()) return;
    setState(() => _phase = _Phase.ready);
    final screen = next;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  static const _maxAttempts = 3;

  /// Sekali mengambil dua foto, memeriksa, lalu menghitung.
  Future<Widget?> _attempt(
    LinearBiliModel? model,
    bool team,
    bool Function() stale,
  ) async {
    final time = DateTime.now();
    final pair = await _service.captureTwoPhotos();
    try {
      if (stale()) return null;
      if (!pair.torchWorked) {
        _fail('Senter tidak menyala saat foto kedua. Coba lagi.');
        return null;
      }
      final ambient = await pair.ambient.readAsBytes();
      final torch = await pair.torch.readAsBytes();
      if (stale()) return null;
      _step('Memeriksa foto...');
      final single = !team && (model?.usesSinglePhoto ?? false);
      final report = await const QualityGate().evaluate(
        ambient: ambient,
        torch: torch,
        thresholds: single
            ? const QualityThresholds()
            : const QualityThresholds.pair(),
      );
      if (stale()) return null;
      if (!report.passed) {
        return RetakeScreen(
          reasons: retakeReasons(quality: report.issues),
          teamTools: team ? _Numbers(report) : null,
        );
      }
      final result = await analyzePair(ambient, torch);
      if (stale()) return null;
      return _resultFor(result, model, time, team);
    } finally {
      // Foto bayi tidak disimpan.
      for (final file in [pair.ambient, pair.torch]) {
        try {
          await File(file.path).delete();
        } catch (_) {}
      }
    }
  }

  Widget _resultFor(
    FeatureResult result,
    LinearBiliModel? model,
    DateTime time,
    bool team,
  ) {
    final features = result.features;
    final tools = team && features != null
        ? _SaveSample(store: _samples, features: features)
        : null;
    final input = model != null && model.usesSinglePhoto
        ? result.photoFeatures
        : features;
    final estimate = input == null || result.issues.isNotEmpty
        ? null
        : estimateBilirubin(model, input);
    final value = estimate?.mgDl;

    // Angka nol atau minus tidak mungkin; berarti fotonya di luar jangkauan.
    if (value == null || value <= 0) {
      return RetakeScreen(
        reasons: retakeReasons(
          features: result.issues,
          status: estimate?.status,
        ),
        teamTools: tools,
      );
    }
    return ResultScreen(mgDl: value, time: time, teamTools: tools);
  }

  @override
  Widget build(BuildContext context) {
    final name = AppStore.watch(context).baby?.name ?? '';
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.camera,
        body: SafeArea(
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.white),
            child: Column(
              children: [
                _header(name),
                Expanded(child: _phase == _Phase.error ? _error() : _camera()),
                _footer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(String name) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: 'Kembali',
          color: Colors.white,
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        Expanded(
          child: Column(
            children: [
              const Text('Cek Bilirubin', style: AppText.h2),
              Text(
                '$name, langkah 2 dari 2',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.small.copyWith(color: const Color(0xFFE9CBD7)),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _phase == _Phase.working
              ? null
              : () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const GuideScreen(review: true),
                  ),
                ),
          tooltip: 'Lihat panduan',
          color: Colors.white,
          disabledColor: Colors.white38,
          icon: const Icon(Icons.help_outline_rounded),
        ),
      ],
    ),
  );

  Widget _error() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const Icon(
            Icons.no_photography_outlined,
            size: 56,
            color: Color(0xFFE9CBD7),
          ),
          const SizedBox(height: 16),
          Text(
            _errorText,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _retry, child: const Text('Coba lagi')),
        ],
      ),
    ),
  );

  Widget _camera() {
    final controller = _service.controller;
    final ready = controller != null && controller.value.isInitialized;
    final working = _phase == _Phase.working;
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        children: [
          Positioned.fill(
            child: ready
                ? _filledPreview(controller)
                : const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
          ),
          if (ready)
            Positioned(
              left: 20,
              right: 20,
              top: 16,
              child: Semantics(
                liveRegion: true,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.camera,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (working)
                          const Padding(
                            padding: EdgeInsets.only(right: 12),
                            child: SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        Flexible(
                          child: Text(
                            working
                                ? _status
                                : 'Paskan kulit dan kartu ke dalam kotak',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Pratinjau memenuhi area. Kotak panduan ikut ukuran gambar penuh, jadi
  /// tetap cocok dengan area yang dianalisis walau tepinya terpotong.
  Widget _filledPreview(CameraController controller) => LayoutBuilder(
    builder: (context, size) {
      final ratio = 1 / controller.value.aspectRatio; // lebar/tinggi, tegak
      var width = size.maxWidth;
      var height = width / ratio;
      if (height < size.maxHeight) {
        height = size.maxHeight;
        width = height * ratio;
      }
      // Kalau potongannya bisa mengenai kotak kulit, tampilkan utuh saja.
      if (size.maxHeight / height < 0.6) {
        return Center(
          child: CameraPreview(controller, child: const GuideBoxes()),
        );
      }
      // Geser ke bawah supaya kotak kartu tetap terlihat.
      final top = (height * 0.945 - size.maxHeight)
          .clamp(0.0, height - size.maxHeight)
          .toDouble();
      return ClipRect(
        child: Stack(
          children: [
            Positioned(
              left: (size.maxWidth - width) / 2,
              top: -top,
              width: width,
              height: height,
              child: CameraPreview(controller, child: const GuideBoxes()),
            ),
          ],
        ),
      );
    },
  );

  Widget _footer() {
    final enabled = _phase == _Phase.ready;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        children: [
          const Wrap(
            alignment: WrapAlignment.center,
            spacing: 22,
            runSpacing: 4,
            children: [
              _Hint(Icons.bolt_rounded, 'Senter otomatis'),
              _Hint(Icons.height_rounded, 'Jarak 10–15 cm'),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            button: true,
            enabled: enabled,
            label: 'Ambil foto',
            child: GestureDetector(
              onTap: enabled ? _run : null,
              child: Container(
                width: 84,
                height: 84,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: enabled ? Colors.white : Colors.white38,
                    width: 4,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: enabled
                        ? AppColors.shutter
                        : AppColors.shutter.withValues(alpha: 0.35),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Tekan sekali, lalu tahan HP tetap diam',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 20, color: const Color(0xFFFFD27A)),
      const SizedBox(width: 6),
      Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Color(0xFFF6DFE8),
        ),
      ),
    ],
  );
}

/// Kotak panduan; posisinya sama dengan area yang dianalisis.
class GuideBoxes extends StatelessWidget {
  const GuideBoxes({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      List<Widget> box(RegionBox b, String label, Color color) {
        final left = b.left * size.maxWidth;
        final top = b.top * size.maxHeight;
        final width = b.width * size.maxWidth;
        final height = b.height * size.maxHeight;
        return [
          Positioned(
            left: left,
            top: top,
            width: width,
            height: height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: color, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          // Label di atas kotak, supaya tidak menutupi area yang difoto.
          Positioned(
            left: 0,
            right: 0,
            bottom: size.maxHeight - top + 6,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.camera,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 3,
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ];
      }

      return Stack(
        children: [
          ...box(skinBox, 'Kulit bayi', Colors.white),
          ...box(cardBox, 'Kartu putih', AppColors.shutter),
        ],
      );
    },
  );
}

/// Angka mentah untuk menyetel ambang. Hanya di mode pengumpulan data.
class _Numbers extends StatelessWidget {
  const _Numbers(this.report);
  final QualityReport report;

  @override
  Widget build(BuildContext context) => SelectableText(
    'Untuk tim: tajam ${report.blurScore.toStringAsFixed(1)}, '
    'terang ${report.meanLumaTorch.toStringAsFixed(0)}, '
    'senter +${report.torchDelta.toStringAsFixed(0)}, '
    'silau ${(report.clipFraction * 100).toStringAsFixed(0)}%, '
    'geser ${(report.shiftFraction * 100).toStringAsFixed(1)}%, '
    'mirip ${report.correlation.toStringAsFixed(2)}',
    style: AppText.small,
  );
}

/// Hanya muncul saat mode pengumpulan data dinyalakan.
class _SaveSample extends StatefulWidget {
  const _SaveSample({required this.store, required this.features});
  final SampleStore store;
  final Map<String, double> features;

  @override
  State<_SaveSample> createState() => _SaveSampleState();
}

class _SaveSampleState extends State<_SaveSample> {
  int? _count;

  Future<void> _save() async {
    final row = await showDialog<String>(
      context: context,
      builder: (_) => SampleDialog(features: widget.features),
    );
    if (row == null) return;
    final count = await widget.store.add(row);
    if (mounted) setState(() => _count = count);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: OutlinedButton(
      onPressed: _count == null ? _save : null,
      child: Text(
        _count == null
            ? 'Simpan sebagai data latih'
            : 'Tersimpan, total $_count data',
      ),
    ),
  );
}
