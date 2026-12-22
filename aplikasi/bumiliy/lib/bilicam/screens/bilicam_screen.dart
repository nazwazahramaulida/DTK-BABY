import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/bilicam_result.dart';
import '../processing/analyzer.dart';
import '../processing/bilirubin_estimator.dart';
import '../processing/feature_extractor.dart';
import '../processing/quality_gate.dart';
import '../services/camera_service.dart';
import '../services/model_loader.dart';
import '../services/sample_store.dart';
import 'sample_dialog.dart';

enum _Phase { starting, ready, working, done, error }

class BiliCamScreen extends StatefulWidget {
  /// Hanya untuk uji di laptop/desktop (tanpa torch). Hanya berlaku di mode
  /// debug. Hasilnya TIDAK valid; di HP biarkan false.
  const BiliCamScreen({super.key, this.debugAllowNoTorch = false});

  final bool debugAllowNoTorch;

  @override
  State<BiliCamScreen> createState() => _BiliCamScreenState();
}

class _BiliCamScreenState extends State<BiliCamScreen>
    with WidgetsBindingObserver {
  final _service = CameraService();

  _Phase _phase = _Phase.starting;
  String _status = '';
  String? _errorText;
  QualityReport? _report;
  CameraLockResult? _lock;
  CapturedPair? _pair;
  FeatureResult? _features;
  BiliEstimate? _estimate;
  LinearBiliModel? _model;
  final _store = SampleStore();
  bool _saved = false;

  /// Angka contoh untuk presentasi (mg/dL). null = mode demo mati.
  /// Dipilih pengguna, TIDAK dihitung dari foto.
  double? _demo;
  bool _suspended = false;

  /// Naik setiap kamera dilepas, supaya proses lama tidak menimpa layar.
  int _session = 0;

  bool get _bypass => widget.debugAllowNoTorch && kDebugMode;

  @override
  void initState() {
    super.initState();
    // Kotak panduan dihitung untuk posisi tegak.
    unawaited(
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
    );
    WidgetsBinding.instance.addObserver(this);
    unawaited(loadModel().then((m) => _model = m));
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_service.dispose()); // mematikan torch lalu membuang controller
    unawaited(SystemChrome.setPreferredOrientations([])); // kembalikan
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_suspended) {
        _suspended = false;
        _start();
      }
      return;
    }
    // Dialog izin kamera juga memicu inactive; abaikan kalau belum siap.
    if (_service.controller == null) return;
    _suspended = true;
    _session++;
    unawaited(_service.dispose()); // torch mati, kamera dilepas
    setState(() => _phase = _Phase.starting);
  }

  String _describe(Object e) {
    if (e is CameraException) {
      return 'Kamera tidak bisa dibuka: ${e.description ?? e.code}';
    }
    return 'Terjadi kesalahan: $e';
  }

  Future<void> _start() async {
    setState(() => _phase = _Phase.starting);
    try {
      await _service.initialize();
      if (!mounted) return;
      setState(() => _phase = _Phase.ready);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.error;
        _errorText = _describe(e);
      });
    }
  }

  void _fail(String text) {
    setState(() {
      _phase = _Phase.error;
      _errorText = text;
    });
  }

  void _retry() {
    if (_service.controller == null) {
      _start();
    } else {
      setState(() => _phase = _Phase.ready);
    }
  }

  Future<void> _run() async {
    final session = _session;
    CapturedPair? shot;
    setState(() {
      _phase = _Phase.working;
      _status = 'Mengunci exposure dan fokus...';
      _report = null;
      _lock = null;
      _pair = null;
      _features = null;
      _estimate = null;
      _saved = false;
    });

    try {
      // Langkah 2
      final lock = await _service.lockExposureAndFocus();
      if (!mounted || session != _session) return;
      _lock = lock;
      if (!lock.isReady && !_bypass) {
        _fail(
          'Penguncian gagal.\n'
          'Torch: ${lock.torchOn ? "OK" : "GAGAL"}, '
          'Exposure: ${lock.exposureLocked ? "OK" : "GAGAL"}, '
          'Fokus: ${lock.focusLocked ? "OK" : "GAGAL"}.\n'
          'Perangkat ini mungkin tidak mendukung torch atau kunci kamera.',
        );
        return;
      }

      // Langkah 3
      setState(() => _status = 'Ambil 2 foto... jangan gerakkan HP.');
      final pair = await _service.captureTwoPhotos();
      shot = pair;
      if (!mounted || session != _session) return;
      if (!pair.torchWorked && !_bypass) {
        _fail('Torch tidak menyala saat foto kedua.');
        return;
      }

      // Langkah 4
      setState(() => _status = 'Memeriksa kualitas foto...');
      final ambientBytes = await pair.ambient.readAsBytes();
      final torchBytes = await pair.torch.readAsBytes();
      final report = await const QualityGate().evaluate(
        ambient: ambientBytes,
        torch: torchBytes,
      );
      if (!mounted || session != _session) return;

      // Langkah 5-7: hanya kalau foto lolos dan penguncian berhasil.
      FeatureResult? features;
      BiliEstimate? estimate;
      if (report.passed && lock.isReady) {
        setState(() => _status = 'Menganalisis warna kulit...');
        features = await analyzePair(ambientBytes, torchBytes);
        if (!mounted || session != _session) return;
        final values = features.features;
        final model = _model;
        final input = model != null && model.usesSinglePhoto
            ? features.photoFeatures
            : values;
        if (input != null) estimate = estimateBilirubin(model, input);
      }
      setState(() {
        _features = features;
        _estimate = estimate;
        _pair = pair;
        _report = report;
        _phase = _Phase.done;
      });
    } catch (e) {
      if (!mounted || session != _session) return;
      _fail(_describe(e));
    } finally {
      await _service.unlockExposureAndFocus();
      // Foto bayi tidak disimpan.
      for (final file in [shot?.ambient, shot?.torch]) {
        if (file == null) continue;
        try {
          await File(file.path).delete();
        } catch (_) {}
      }
    }
  }

  Future<void> _saveSample() async {
    final row = await showDialog<String>(
      context: context,
      builder: (_) => SampleDialog(features: _features!.features!),
    );
    if (row == null) return;
    final count = await _store.add(row);
    if (!mounted) return;
    setState(() => _saved = true);
    _toast('Tersimpan. Total $count data.');
  }

  Future<void> _copyCsv() async {
    final count = (await _store.rows()).length;
    await Clipboard.setData(ClipboardData(text: await _store.csv()));
    if (!mounted) return;
    _toast('$count data disalin sebagai CSV.');
  }

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final controller = _service.controller;
    final hasPreview = controller != null && controller.value.isInitialized;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: BackButton(color: Colors.white),
                ),
                Text(
                  'BiliCam · mode riset',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: hasPreview
                    ? CameraPreview(controller, child: const _GuideOverlay())
                    : const CircularProgressIndicator(),
              ),
            ),
            _buildPanel(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPanel(BuildContext context) {
    final media = MediaQuery.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 16 + media.padding.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.42),
        child: SingleChildScrollView(child: _panelContent(context)),
      ),
    );
  }

  Widget _panelContent(BuildContext context) {
    switch (_phase) {
      case _Phase.starting:
        return const Center(child: Text('Menyiapkan kamera...'));
      case _Phase.ready:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Step(1, 'Taruh kartu putih matte di samping kulit'),
            const _Step(2, 'Pas-kan kulit dan kartu di dalam kotak'),
            const _Step(3, 'Jarak 10-15 cm, jangan sorot mata bayi'),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _run,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Mulai'),
            ),
            const SizedBox(height: 8),
            const Text('Mode demo (angka contoh):'),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                for (final (label, value) in const [
                  ('Mati', null),
                  ('Rendah', 4.0),
                  ('Sedang', 10.0),
                  ('Tinggi', 17.0),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: _demo == value,
                    onSelected: (_) => setState(() => _demo = value),
                  ),
              ],
            ),
            TextButton(
              onPressed: _copyCsv,
              child: const Text('Salin data latih (CSV)'),
            ),
            const _Notice(),
          ],
        );
      case _Phase.working:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _status,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            const LinearProgressIndicator(minHeight: 8),
            const SizedBox(height: 12),
            const Text('Tahan HP tetap diam.', textAlign: TextAlign.center),
          ],
        );
      case _Phase.error:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 8),
            Text(
              _errorText ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _retry, child: const Text('Coba lagi')),
          ],
        );
      case _Phase.done:
        return _doneContent();
    }
  }

  Widget _doneContent() {
    final r = _report!;
    final lock = _lock;
    final pair = _pair;
    final ok = r.passed && (_features?.issues.isEmpty ?? true);
    final problems = [
      for (final issue in r.issues) issue.message,
      for (final issue in _features?.issues ?? const <FeatureIssue>[])
        issue.message,
    ];
    String f(double v, [int d = 1]) => v.toStringAsFixed(d);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          ok ? Icons.check_circle : Icons.warning_amber_rounded,
          size: 44,
          color: ok ? Colors.green.shade700 : Colors.orange.shade800,
        ),
        const SizedBox(height: 6),
        Text(
          ok ? 'Foto bagus' : 'Foto perlu diulang',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (_bypass && lock != null && !lock.isReady)
          const Text('MODE UJI: torch/kunci kamera gagal, hasil tidak valid.'),
        for (final message in problems)
          Card(
            elevation: 0,
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(message),
            ),
          ),
        if (_demo != null)
          _DemoResult(_demo!)
        else if (_estimate != null)
          Text(_estimate!.message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton(onPressed: _retry, child: const Text('Ulangi')),
        if (_features?.features != null && !_saved) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _saveSample,
            child: const Text('Simpan sebagai data latih'),
          ),
        ],
        const SizedBox(height: 8),
        const _Notice(),
        ExpansionTile(
          title: const Text('Detail teknis'),
          shape: const Border(),
          children: [
            Text(
              'Ketajaman: ${f(r.blurScore)}\n'
              'Kecerahan tanpa torch: ${f(r.meanLumaAmbient)}\n'
              'Kecerahan dengan torch: ${f(r.meanLumaTorch)}\n'
              'Selisih torch: ${f(r.torchDelta)}\n'
              'Piksel jenuh: ${f(r.clipFraction * 100)}%\n'
              'Pergeseran antar foto: ${f(r.shiftFraction * 100)}%\n'
              'Korelasi tepi: ${f(r.correlation, 2)}\n'
              'Jeda foto 1 ke 2: ${pair?.gap.inMilliseconds ?? "-"} ms',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}

class _DemoResult extends StatelessWidget {
  const _DemoResult(this.mgDl);
  final double mgDl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.orange.shade800, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            'SIMULASI',
            style: TextStyle(
              color: Colors.orange.shade800,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            '${mgDl.toStringAsFixed(1)} mg/dL',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const Text(
            'Angka contoh, bukan hasil pemeriksaan bayi ini.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.number, this.text);
  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: scheme.primary,
            foregroundColor: Colors.white,
            child: Text('$number', style: const TextStyle(fontSize: 13)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8DCE7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(safetyNotice, style: TextStyle(fontSize: 12)),
    );
  }
}

/// Kotak panduan di atas pratinjau; posisinya sama dengan area yang dianalisis.
class _GuideOverlay extends StatelessWidget {
  const _GuideOverlay();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, size) {
        Widget box(RegionBox b, String label) => Positioned(
          left: b.left * size.maxWidth,
          top: b.top * size.maxHeight,
          width: b.width * size.maxWidth,
          height: b.height * size.maxHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(label, style: const TextStyle(color: Colors.white)),
            ),
          ),
        );
        return Stack(
          children: [box(skinBox, 'Kulit'), box(cardBox, 'Kartu putih')],
        );
      },
    );
  }
}
