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
import '../services/result_store.dart';
import '../services/sample_store.dart';
import 'bilicam_colors.dart';
import 'sample_dialog.dart';
import 'saved_screen.dart';

enum _Phase { starting, ready, working, done, error }

const _howTo =
    'Letakkan kartu putih matte di samping kulit. Kulit '
    'di kotak atas, kartu di kotak bawah, jarak sekitar 10-15 cm. '
    'Jangan arahkan torch ke mata bayi.';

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
  final _sampleStore = SampleStore();
  final _resultStore = ResultStore();
  bool _saved = false; // data latih sudah disimpan
  bool _resultSaved = false; // hasil sudah disimpan ke rapor
  bool _suspended = false;
  int _savedCount = 0; // jumlah hasil di rapor

  /// Angka contoh untuk presentasi (mg/dL). null = mode demo mati.
  /// Dipilih pengguna, TIDAK dihitung dari foto.
  double? _demo;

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
    unawaited(_loadSavedCount());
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
      _resultSaved = false;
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
    final count = await _sampleStore.add(row);
    if (!mounted) return;
    setState(() => _saved = true);
    _toast('Tersimpan. Total $count data latih.');
  }

  /// Simpan angka yang sedang tampil ke rapor.
  Future<void> _saveResult(double mgDl, double? errorMgDl, bool simulated) async {
    final count = await _resultStore.add(
      SavedResult(
        time: DateTime.now(),
        mgDl: mgDl,
        errorMgDl: errorMgDl,
        simulated: simulated,
      ),
    );
    if (!mounted) return;
    setState(() {
      _resultSaved = true;
      _savedCount = count;
    });
    _toast('Tersimpan di rapor. Total $count hasil.');
  }

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _loadSavedCount() async {
    final n = (await _resultStore.all()).length;
    if (!mounted) return;
    setState(() => _savedCount = n);
  }

  Future<void> _openSaved() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            SavedScreen(results: _resultStore, samples: _sampleStore),
      ),
    );
    await _loadSavedCount();
  }

  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cara pakai'),
        content: const SingleChildScrollView(
          child: Text('$_howTo\n\n$safetyNotice'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _pickMode() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      builder: (ctx) {
        Widget option(String label, double? value) => ListTile(
          title: Text(label),
          trailing: _demo == value
              ? const Icon(Icons.check, color: BiliColors.pink)
              : null,
          onTap: () {
            setState(() => _demo = value);
            Navigator.pop(ctx);
          },
        );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
                child: Text(
                  'Mode',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  'Mode demo menampilkan angka contoh, bukan hasil dari foto, '
                  'dan diberi label SIMULASI.',
                  style: TextStyle(fontSize: 12, color: BiliColors.muted),
                ),
              ),
              option('Riset (angka dari model)', null),
              option('Demo · Rendah (4,0 mg/dL)', 4.0),
              option('Demo · Sedang (10,0 mg/dL)', 10.0),
              option('Demo · Tinggi (17,0 mg/dL)', 17.0),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------- tampilan

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildMetrics(),
                Expanded(child: _buildCamera()),
                _buildInfoRow(),
                _buildBottomBar(),
              ],
            ),
            if (_phase == _Phase.working) _buildWorkingOverlay(),
            if (_phase == _Phase.done) _buildResultOverlay(),
            if (_phase == _Phase.error) _buildErrorOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildMetrics() {
    final r = _phase == _Phase.done ? _report : null;
    const t = QualityThresholds();
    String f(double v, int d) => v.toStringAsFixed(d);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: _Metric(
              label: 'TAJAM',
              value: r == null ? null : f(r.blurScore, 0),
              fill: r == null ? 0 : r.blurScore / (t.minBlurScore * 4),
              ok: r == null || r.blurScore >= t.minBlurScore,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _Metric(
              label: 'CAHAYA',
              value: r == null ? null : f(r.meanLumaTorch, 0),
              fill: r == null ? 0 : r.meanLumaTorch / 255,
              ok: r == null || r.meanLumaTorch >= t.minMeanLuma,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _Metric(
              label: 'GERAK',
              value: r == null ? null : '${f(r.shiftFraction * 100, 1)}%',
              fill: r == null ? 0 : r.shiftFraction / t.maxShiftFraction,
              ok: r == null || r.shiftFraction <= t.maxShiftFraction,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCamera() {
    final controller = _service.controller;
    final hasPreview = controller != null && controller.value.isInitialized;
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        children: [
          Positioned.fill(
            child: hasPreview
                ? _filledPreview(controller)
                : const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
          ),
          Positioned(
            left: 4,
            top: 4,
            child: BackButton(
              color: Colors.white,
              style: IconButton.styleFrom(backgroundColor: Colors.black26),
            ),
          ),
        ],
      ),
    );
  }

  /// Pratinjau memenuhi area. Kotak panduan ikut ukuran gambar penuh, jadi
  /// tetap cocok dengan area yang dianalisis walau tepinya terpotong.
  Widget _filledPreview(CameraController controller) {
    return LayoutBuilder(
      builder: (context, size) {
        final ratio = 1 / controller.value.aspectRatio; // lebar/tinggi, tegak
        var width = size.maxWidth;
        var height = width / ratio;
        if (height < size.maxHeight) {
          height = size.maxHeight;
          width = height * ratio;
        }
        // Kalau potongannya bisa mengenai kotak KULIT, tampilkan utuh saja.
        if (size.maxHeight / height < 0.6) {
          return Center(
            child: CameraPreview(controller, child: const _GuideOverlay()),
          );
        }
        // Geser ke bawah supaya kotak KARTU tetap terlihat.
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
                child: CameraPreview(controller, child: const _GuideOverlay()),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoRow() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: BiliColors.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const _InfoItem('SENTER', 'OTO'),
          const _InfoItem('JARAK', '10–15 cm'),
          const _InfoItem('FOTO', '2×'),
          _InfoItem(
            'MODE',
            _demo == null ? 'RISET' : 'DEMO',
            onTap: _phase == _Phase.ready ? _pickMode : null,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [_savedButton(), _captureButton(), _helpButton()],
      ),
    );
  }

  Widget _savedButton() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Semantics(
          button: true,
          label: 'Hasil tersimpan',
          child: GestureDetector(
            onTap: _openSaved,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: BiliColors.swatch,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        if (_savedCount > 0)
          Positioned(
            right: -6,
            top: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: BiliColors.pink,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$_savedCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _captureButton() {
    final enabled = _phase == _Phase.ready;
    return Semantics(
      button: true,
      label: 'Mulai ambil foto',
      child: GestureDetector(
        onTap: enabled ? _run : null,
        child: Container(
          width: 84,
          height: 84,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: BiliColors.line, width: 3),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: enabled ? BiliColors.pink : BiliColors.pinkOff,
            ),
          ),
        ),
      ),
    );
  }

  Widget _helpButton() {
    return Material(
      color: BiliColors.soft,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _showHelp,
        child: const SizedBox(
          width: 56,
          height: 56,
          child: Center(
            child: Text(
              '?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: BiliColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _overlay({required Widget child}) {
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black54,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 360,
                  maxHeight: MediaQuery.sizeOf(context).height * 0.8,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle({required bool primary}) {
    return FilledButton.styleFrom(
      backgroundColor: primary ? BiliColors.pink : BiliColors.soft,
      foregroundColor: primary ? Colors.white : BiliColors.ink,
      disabledBackgroundColor: BiliColors.soft,
      disabledForegroundColor: BiliColors.muted,
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  Widget _buildWorkingOverlay() {
    return _overlay(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LinearProgressIndicator(color: BiliColors.pink),
          const SizedBox(height: 16),
          Text(_status, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          const Text(
            'Tahan HP tetap diam.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: BiliColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorOverlay() {
    return _overlay(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_errorText ?? 'Terjadi kesalahan.'),
          const SizedBox(height: 16),
          FilledButton(
            style: _buttonStyle(primary: true),
            onPressed: _retry,
            child: const Text('Coba lagi'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: const Text('Kembali'),
          ),
        ],
      ),
    );
  }

  Widget _buildResultOverlay() {
    final r = _report!;
    final lock = _lock;
    final pair = _pair;
    final featureIssues = _features?.issues ?? const <FeatureIssue>[];
    final accepted = r.passed && featureIssues.isEmpty;
    final est = _estimate;
    String f(double v, [int d = 1]) => v.toStringAsFixed(d);

    // Angka yang ditampilkan: contoh (mode demo) atau dari model.
    final simulated = accepted && _demo != null;
    final double? modelValue = (est != null && est.status == EstimateStatus.ok)
        ? est.mgDl
        : null;
    final double? number = !accepted ? null : (_demo ?? modelValue);
    final double? errorMgDl = simulated ? null : est?.typicalErrorMgDl;

    final String label;
    final Color labelColor;
    if (!accepted) {
      label = 'FOTO DITOLAK';
      labelColor = BiliColors.fail;
    } else if (simulated) {
      label = 'SIMULASI · angka contoh';
      labelColor = BiliColors.warn;
    } else if (number != null) {
      label = 'ESTIMASI EKSPERIMEN';
      labelColor = BiliColors.warn;
    } else {
      label = 'TIDAK ADA ANGKA';
      labelColor = BiliColors.warn;
    }

    final canSaveSample = _features?.features != null && !_saved;

    return _overlay(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 12),
          if (accepted) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  number != null ? f(number) : '—',
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w700,
                    color: BiliColors.ink,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'mg/dL',
                  style: TextStyle(fontSize: 16, color: BiliColors.muted),
                ),
              ],
            ),
            if (number != null) ...[
              const SizedBox(height: 8),
              _RangeBar(value: number, max: 25),
              const SizedBox(height: 8),
              Text(
                simulated
                    ? 'Bukan hasil periksa bayi. Cek TcB/TSB ke nakes.'
                    : 'Estimasi eksperimen'
                          '${errorMgDl == null ? '' : ' (galat data latih ±${f(errorMgDl)})'}. '
                          'Angka rendah belum tentu aman. Cek TcB/TSB ke nakes.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: BiliColors.ink),
              ),
            ] else ...[
              const SizedBox(height: 8),
              Text(
                est?.message ?? 'Angka belum bisa dihitung untuk foto ini.',
                textAlign: TextAlign.center,
              ),
            ],
          ] else ...[
            for (final issue in r.issues)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• ${issue.message}'),
              ),
            for (final issue in featureIssues)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• ${issue.message}'),
              ),
          ],
          if (_bypass && lock != null && !lock.isReady)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'MODE UJI: torch/kunci kamera gagal, hasil tidak valid.',
                textAlign: TextAlign.center,
              ),
            ),
          if (number == null) ...[
            const SizedBox(height: 12),
            const Text(
              'Bukan berarti bayi aman. Cek TcB/TSB ke nakes.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: BiliColors.ink),
            ),
          ],
          if (!simulated) Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: const Text(
                'Detail teknis',
                style: TextStyle(fontSize: 12, color: BiliColors.muted),
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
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
                ),
                if (canSaveSample)
                  TextButton(
                    onPressed: _saveSample,
                    child: const Text('Simpan sebagai data latih'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: _buttonStyle(primary: true),
                  onPressed: _retry,
                  child: const Text('Ulangi'),
                ),
              ),
              if (number != null) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: _buttonStyle(primary: false),
                    onPressed: _resultSaved
                        ? null
                        : () => _saveResult(number, errorMgDl, simulated),
                    child: Text(_resultSaved ? 'Tersimpan' : 'Simpan'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.fill,
    required this.ok,
  });

  final String label;
  final String? value;
  final double fill;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1,
            color: BiliColors.muted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value ?? '—',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: BiliColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 2,
          width: double.infinity,
          child: Stack(
            children: [
              const Positioned.fill(child: ColoredBox(color: BiliColors.track)),
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: (value == null ? 0.0 : fill)
                      .clamp(0.0, 1.0)
                      .toDouble(),
                  child: ColoredBox(
                    color: ok ? BiliColors.pink : BiliColors.fail,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem(this.label, this.value, {this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            letterSpacing: 1,
            color: BiliColors.muted,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: BiliColors.ink,
              ),
            ),
            if (onTap != null)
              const Icon(Icons.expand_more, size: 14, color: BiliColors.muted),
          ],
        ),
      ],
    );
    if (onTap == null) return content;
    return InkWell(onTap: onTap, child: content);
  }
}

/// Garis skala 0..[max] dengan penanda posisi nilai.
class _RangeBar extends StatelessWidget {
  const _RangeBar({required this.value, required this.max});

  final double value;
  final double max;

  @override
  Widget build(BuildContext context) {
    final p = (value / max).clamp(0.0, 1.0).toDouble();
    return Column(
      children: [
        SizedBox(
          height: 12,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 3,
                width: double.infinity,
                color: BiliColors.line,
              ),
              Align(
                alignment: Alignment(p * 2 - 1, 0),
                child: Container(
                  width: 3,
                  height: 12,
                  color: BiliColors.pink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '0',
              style: TextStyle(fontSize: 11, color: BiliColors.muted),
            ),
            Text(
              max.toStringAsFixed(0),
              style: const TextStyle(fontSize: 11, color: BiliColors.muted),
            ),
          ],
        ),
      ],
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
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _BracketPainter()),
              ),
              Positioned(
                left: 8,
                top: 6,
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
        );
        return Stack(
          children: [
            box(skinBox, 'KULIT'),
            box(cardBox, 'KARTU'),
            Positioned(
              left: (skinBox.left + skinBox.width / 2) * size.maxWidth - 9,
              top: (skinBox.top + skinBox.height / 2) * size.maxHeight - 9,
              child: const Icon(Icons.add, color: Colors.white70, size: 18),
            ),
          ],
        );
      },
    );
  }
}

/// Empat sudut siku-siku (gaya bidikan kamera).
class _BracketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final len = (size.shortestSide * 0.3).clamp(10.0, 22.0).toDouble();
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, len)
        ..lineTo(0, 0)
        ..lineTo(len, 0)
        ..moveTo(w - len, 0)
        ..lineTo(w, 0)
        ..lineTo(w, len)
        ..moveTo(w, h - len)
        ..lineTo(w, h)
        ..lineTo(w - len, h)
        ..moveTo(len, h)
        ..lineTo(0, h)
        ..lineTo(0, h - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
