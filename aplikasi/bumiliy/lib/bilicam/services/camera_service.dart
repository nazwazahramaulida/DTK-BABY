import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show DeviceOrientation;

/// Status penguncian yang benar-benar diterapkan (Langkah 2).
class CameraLockResult {
  final bool torchOn;
  final bool exposureLocked;
  final bool focusLocked;

  const CameraLockResult({
    required this.torchOn,
    required this.exposureLocked,
    required this.focusLocked,
  });

  /// Fokus tidak wajib: banyak HP menolak menguncinya, dan buram sedikit
  /// tidak mengubah rata-rata warna.
  bool get isReady => torchOn && exposureLocked;
}

/// Dua foto berurutan (Langkah 3).
class CapturedPair {
  /// Foto 1: tanpa torch (hanya cahaya ruangan).
  final XFile ambient;

  /// Foto 2: dengan torch.
  final XFile torch;

  /// Waktu total dari mulai foto 1 sampai foto 2 selesai (termasuk warm-up).
  final Duration gap;

  /// false jika perangkat menolak menyalakan torch untuk foto 2.
  final bool torchWorked;

  const CapturedPair({
    required this.ambient,
    required this.torch,
    required this.gap,
    required this.torchWorked,
  });
}

class CameraService {
  CameraController? _controller;

  CameraController? get controller => _controller;

  Future<void> initialize() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      throw CameraException('no_camera', 'Kamera tidak ditemukan');
    }

    final backCamera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    final controller = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await controller.initialize();
      try {
        await controller.lockCaptureOrientation(DeviceOrientation.portraitUp);
      } catch (e) {
        debugPrint('Kunci orientasi gagal: $e');
      }
    } catch (_) {
      await controller.dispose();
      rethrow;
    }

    _controller = controller;
  }

  // ---------------------------------------------------------------------------
  // Langkah 2: torch + kunci exposure/fokus
  // ---------------------------------------------------------------------------

  /// Nyalakan / matikan torch. Return false jika perangkat menolak.
  /// Menangkap semua error (termasuk UnimplementedError di web/desktop).
  Future<bool> setTorch(bool on) async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return false;
    try {
      await c.setFlashMode(on ? FlashMode.torch : FlashMode.off);
      return true;
    } catch (e) {
      debugPrint('Torch gagal: $e');
      return false;
    }
  }

  /// Nyalakan torch, biarkan kamera menyesuaikan diri, lalu kunci
  /// exposure + fokus. Torch dimatikan kembali di akhir.
  Future<CameraLockResult> lockExposureAndFocus({
    Duration settle = const Duration(milliseconds: 1200),
  }) async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      return const CameraLockResult(
        torchOn: false,
        exposureLocked: false,
        focusLocked: false,
      );
    }

    // 1. Torch menyala dulu (kondisi yang jadi acuan penguncian).
    final torchOk = await setTorch(true);

    // 2. Mode auto + titik ukur di tengah frame.
    try {
      await c.setExposureMode(ExposureMode.auto);
      await c.setFocusMode(FocusMode.auto);
      await c.setExposurePoint(const Offset(0.5, 0.5));
      await c.setFocusPoint(const Offset(0.5, 0.5));
    } catch (e) {
      // Tidak fatal: sebagian HP tidak mendukung titik ukur.
      debugPrint('Setel titik ukur gagal: $e');
    }

    // Sedikit lebih gelap, supaya kartu putih tidak jenuh kena senter.
    try {
      final lowest = await c.getMinExposureOffset();
      await c.setExposureOffset(math.max(lowest, -0.7));
    } catch (e) {
      debugPrint('Atur exposure gagal: $e');
    }

    // 3. Beri waktu AE/AF konvergen (plugin tidak punya callback "sudah fokus").
    await Future.delayed(settle);

    // 4. Kunci.
    var exposureLocked = false;
    var focusLocked = false;
    try {
      await c.setExposureMode(ExposureMode.locked);
      exposureLocked = c.value.exposureMode == ExposureMode.locked;
    } catch (e) {
      debugPrint('Kunci exposure gagal: $e');
    }
    try {
      await c.setFocusMode(FocusMode.locked);
      focusLocked = c.value.focusMode == FocusMode.locked;
    } catch (e) {
      debugPrint('Kunci fokus gagal: $e');
    }

    // 5. Torch dimatikan lagi; captureTwoPhotos yang mengatur nyala/mati.
    await setTorch(false);

    return CameraLockResult(
      torchOn: torchOk,
      exposureLocked: exposureLocked,
      focusLocked: focusLocked,
    );
  }

  /// Kembalikan ke mode auto dan matikan torch (batal / selesai / background).
  Future<void> unlockExposureAndFocus() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    try {
      await c.setExposureMode(ExposureMode.auto);
      await c.setFocusMode(FocusMode.auto);
      await c.setExposureOffset(0);
    } catch (_) {}
    await setTorch(false);
  }

  // ---------------------------------------------------------------------------
  // Langkah 3: dua foto berurutan
  // ---------------------------------------------------------------------------

  /// Foto 1 tanpa torch, lalu foto 2 dengan torch, secepat mungkin.
  /// Panggil setelah [lockExposureAndFocus]. Torch selalu dimatikan di akhir.
  Future<CapturedPair> captureTwoPhotos({
    Duration torchWarmup = const Duration(milliseconds: 250),
  }) async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      throw StateError('Kamera belum siap.');
    }
    if (c.value.isTakingPicture) {
      throw StateError('Kamera sedang mengambil foto.');
    }

    final sw = Stopwatch()..start();
    try {
      // Foto 1: pastikan torch mati -> hanya cahaya ruangan.
      await setTorch(false);
      final ambient = await c.takePicture();

      // Foto 2: torch menyala, beri jeda singkat agar LED stabil.
      final torchWorked = await setTorch(true);
      await Future.delayed(torchWarmup);
      final torch = await c.takePicture();

      sw.stop();
      return CapturedPair(
        ambient: ambient,
        torch: torch,
        gap: sw.elapsed,
        torchWorked: torchWorked,
      );
    } finally {
      await setTorch(false);
    }
  }

  Future<void> dispose() async {
    final c = _controller;
    // Lepas referensi dulu supaya layar tidak memakai controller yang dibuang.
    _controller = null;
    if (c == null) return;
    try {
      await c.setFlashMode(FlashMode.off); // torch mati sebelum dibuang
    } catch (_) {}
    await c.dispose();
  }
}
