import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:image/image.dart' as img;

/// Alasan sebuah pasangan foto ditolak.
enum QualityIssue { blurry, tooDark, glare, motion, weakTorchSignal }

extension QualityIssueText on QualityIssue {
  String get message {
    switch (this) {
      case QualityIssue.blurry:
        return 'Foto buram. Tahan HP lebih stabil dan jaga jarak sekitar '
            '10-15 cm agar fokus tajam.';
      case QualityIssue.tooDark:
        return 'Foto bertorch terlalu gelap. Dekatkan HP ke kulit.';
      case QualityIssue.glare:
        return 'Ada area silau (terlalu terang). Ubah sudut HP agar cahaya '
            'torch tidak memantul langsung ke lensa.';
      case QualityIssue.motion:
        return 'HP atau bayi bergerak di antara dua foto. Ulangi dan jangan '
            'bergerak sampai selesai.';
      case QualityIssue.weakTorchSignal:
        return 'Cahaya torch hampir tidak terlihat di foto. Dekatkan HP atau '
            'kurangi cahaya ruangan yang terlalu terang.';
    }
  }
}

/// Ambang batas. SEMUA NILAI DEFAULT ADALAH TEBAKAN AWAL, belum dikalibrasi.
/// Setel setelah melihat angka asli dari beberapa HP.
class QualityThresholds {
  /// Variansi Laplacian minimum (makin besar = makin tajam).
  final double minBlurScore;

  /// Rata-rata luma (0-255) minimum untuk foto bertorch.
  final double minMeanLuma;

  /// Kanal RGB >= [clipLevel] dihitung "silau/jenuh".
  final int clipLevel;

  /// Maksimum porsi piksel jenuh pada foto bertorch (0-1).
  final double maxClipFraction;

  /// Maksimum pergeseran antar foto, sebagai porsi lebar gambar (0-1).
  final double maxShiftFraction;

  /// Korelasi minimum antara tepi foto 1 dan foto 2 (-1..1).
  final double minCorrelation;

  /// Minimum kenaikan rata-rata luma akibat torch (foto 2 - foto 1).
  final double minTorchDelta;

  /// Porsi bagian tengah frame yang dianalisis (0-1).
  final double roiFraction;

  /// Lebar gambar saat dianalisis (piksel). Kecil = cepat di HP low-end.
  final int analysisWidth;

  const QualityThresholds({
    this.minBlurScore = 40,
    this.minMeanLuma = 60,
    this.clipLevel = 250,
    this.maxClipFraction = 0.05,
    this.maxShiftFraction = 0.02,
    this.minCorrelation = 0.30,
    this.minTorchDelta = 12,
    this.roiFraction = 0.6,
    this.analysisWidth = 320,
  });
}

/// Hasil pemeriksaan: daftar masalah + angka mentah (untuk menyetel ambang).
class QualityReport {
  final List<QualityIssue> issues;
  final double blurScore;
  final double meanLumaAmbient;
  final double meanLumaTorch;
  final double torchDelta;
  final double clipFraction;
  final double shiftFraction;
  final double correlation;

  const QualityReport({
    required this.issues,
    required this.blurScore,
    required this.meanLumaAmbient,
    required this.meanLumaTorch,
    required this.torchDelta,
    required this.clipFraction,
    required this.shiftFraction,
    required this.correlation,
  });

  bool get passed => issues.isEmpty;
}

class QualityGate {
  const QualityGate();

  /// Periksa pasangan foto (bytes JPEG). Berjalan di isolate terpisah.
  Future<QualityReport> evaluate({
    required Uint8List ambient,
    required Uint8List torch,
    QualityThresholds thresholds = const QualityThresholds(),
  }) {
    return compute(_evaluate, _EvalArgs(ambient, torch, thresholds));
  }
}

// -----------------------------------------------------------------------------
// Implementasi (top-level supaya bisa dijalankan lewat compute/isolate)
// -----------------------------------------------------------------------------

class _EvalArgs {
  const _EvalArgs(this.ambient, this.torch, this.thresholds);
  final Uint8List ambient;
  final Uint8List torch;
  final QualityThresholds thresholds;
}

class _Plane {
  const _Plane(this.w, this.h, this.data);
  final int w;
  final int h;
  final Float32List data;
}

class _Decoded {
  const _Decoded(this.luma, this.maxChannel);
  final _Plane luma;
  final Uint8List maxChannel;
}

class _Roi {
  const _Roi(this.x0, this.y0, this.x1, this.y1);
  final int x0;
  final int y0;
  final int x1; // eksklusif
  final int y1; // eksklusif
}

class _Shift {
  const _Shift(this.dx, this.dy, this.corr);
  final int dx;
  final int dy;
  final double corr;
}

QualityReport _evaluate(_EvalArgs args) {
  final t = args.thresholds;
  final amb = _decode(args.ambient, t.analysisWidth);
  final tor = _decode(args.torch, t.analysisWidth);

  if (amb.luma.w != tor.luma.w || amb.luma.h != tor.luma.h) {
    throw StateError('Ukuran dua foto berbeda.');
  }

  final roi = _roi(tor.luma.w, tor.luma.h, t.roiFraction);

  final meanA = _mean(amb.luma, roi);
  final meanB = _mean(tor.luma, roi);
  final delta = meanB - meanA;
  final blur = _blurScore(tor.luma, roi);
  final clip = _clipFraction(tor.maxChannel, tor.luma.w, roi, t.clipLevel);

  // Gerak: bandingkan peta tepi (gradien) di resolusi setengah. Peta tepi
  // tidak peka terhadap beda kecerahan antara foto tanpa dan dengan torch.
  final gA = _gradient(_downscale2(amb.luma));
  final gB = _gradient(_downscale2(tor.luma));
  final shift = _bestShift(gA, gB, t.roiFraction, 6);
  final shiftMag = math.sqrt(
    (shift.dx * shift.dx + shift.dy * shift.dy).toDouble(),
  );
  final shiftFraction = shiftMag / gA.w;

  final issues = <QualityIssue>[];
  if (blur < t.minBlurScore) issues.add(QualityIssue.blurry);
  if (meanB < t.minMeanLuma) issues.add(QualityIssue.tooDark);
  if (clip > t.maxClipFraction) issues.add(QualityIssue.glare);
  if (shiftFraction > t.maxShiftFraction || shift.corr < t.minCorrelation) {
    issues.add(QualityIssue.motion);
  }
  if (delta < t.minTorchDelta) issues.add(QualityIssue.weakTorchSignal);

  return QualityReport(
    issues: issues,
    blurScore: blur,
    meanLumaAmbient: meanA,
    meanLumaTorch: meanB,
    torchDelta: delta,
    clipFraction: clip,
    shiftFraction: shiftFraction,
    correlation: shift.corr,
  );
}

_Decoded _decode(Uint8List bytes, int width) {
  final raw = img.decodeImage(bytes);
  if (raw == null) {
    throw const FormatException('Foto tidak bisa dibaca.');
  }
  final decoded = img.bakeOrientation(raw);
  final small = decoded.width > width
      ? img.copyResize(
          decoded,
          width: width,
          interpolation: img.Interpolation.average,
        )
      : decoded;

  final w = small.width;
  final h = small.height;
  final luma = Float32List(w * h);
  final maxCh = Uint8List(w * h);

  for (final p in small) {
    final i = p.y * w + p.x;
    final r = p.r.toDouble();
    final g = p.g.toDouble();
    final b = p.b.toDouble();
    luma[i] = 0.299 * r + 0.587 * g + 0.114 * b;
    maxCh[i] = math.max(r, math.max(g, b)).toInt();
  }
  return _Decoded(_Plane(w, h, luma), maxCh);
}

_Roi _roi(int w, int h, double fraction) {
  final mx = ((1 - fraction) / 2 * w).round();
  final my = ((1 - fraction) / 2 * h).round();
  return _Roi(mx, my, w - mx, h - my);
}

double _mean(_Plane p, _Roi r) {
  double sum = 0;
  var n = 0;
  for (var y = r.y0; y < r.y1; y++) {
    final row = y * p.w;
    for (var x = r.x0; x < r.x1; x++) {
      sum += p.data[row + x];
      n++;
    }
  }
  return n == 0 ? 0 : sum / n;
}

/// Variansi Laplacian: ukuran standar ketajaman.
double _blurScore(_Plane p, _Roi r) {
  final x0 = math.max(r.x0, 1);
  final y0 = math.max(r.y0, 1);
  final x1 = math.min(r.x1, p.w - 1);
  final y1 = math.min(r.y1, p.h - 1);
  double sum = 0;
  double sumSq = 0;
  var n = 0;
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      final i = y * p.w + x;
      final l =
          p.data[i - 1] +
          p.data[i + 1] +
          p.data[i - p.w] +
          p.data[i + p.w] -
          4 * p.data[i];
      sum += l;
      sumSq += l * l;
      n++;
    }
  }
  if (n == 0) return 0;
  final m = sum / n;
  return sumSq / n - m * m;
}

double _clipFraction(Uint8List maxCh, int w, _Roi r, int level) {
  var clipped = 0;
  var n = 0;
  for (var y = r.y0; y < r.y1; y++) {
    final row = y * w;
    for (var x = r.x0; x < r.x1; x++) {
      if (maxCh[row + x] >= level) clipped++;
      n++;
    }
  }
  return n == 0 ? 0 : clipped / n;
}

_Plane _downscale2(_Plane p) {
  final w2 = p.w ~/ 2;
  final h2 = p.h ~/ 2;
  final out = Float32List(w2 * h2);
  for (var y = 0; y < h2; y++) {
    for (var x = 0; x < w2; x++) {
      final i = (2 * y) * p.w + 2 * x;
      out[y * w2 + x] =
          (p.data[i] + p.data[i + 1] + p.data[i + p.w] + p.data[i + p.w + 1]) /
          4;
    }
  }
  return _Plane(w2, h2, out);
}

_Plane _gradient(_Plane p) {
  final out = Float32List(p.w * p.h);
  for (var y = 1; y < p.h - 1; y++) {
    for (var x = 1; x < p.w - 1; x++) {
      final i = y * p.w + x;
      final gx = p.data[i + 1] - p.data[i - 1];
      final gy = p.data[i + p.w] - p.data[i - p.w];
      out[i] = math.sqrt(gx * gx + gy * gy);
    }
  }
  return _Plane(p.w, p.h, out);
}

/// Cari pergeseran (dx, dy) dalam +-[radius] piksel yang membuat peta tepi
/// foto 1 paling cocok dengan foto 2. Mengembalikan korelasi terbaik.
_Shift _bestShift(_Plane a, _Plane b, double roiFraction, int radius) {
  final roi = _roi(a.w, a.h, roiFraction);
  final x0 = roi.x0 + radius;
  final y0 = roi.y0 + radius;
  final x1 = roi.x1 - radius;
  final y1 = roi.y1 - radius;
  if (x1 <= x0 || y1 <= y0) return const _Shift(0, 0, 0);

  var best = _Shift(0, 0, _ncc(a, b, x0, y0, x1, y1, 0, 0));
  for (var dy = -radius; dy <= radius; dy++) {
    for (var dx = -radius; dx <= radius; dx++) {
      if (dx == 0 && dy == 0) continue;
      final c = _ncc(a, b, x0, y0, x1, y1, dx, dy);
      // Harus lebih baik secara berarti agar noise tidak dianggap gerak.
      if (c > best.corr + 0.005) best = _Shift(dx, dy, c);
    }
  }
  return best;
}

/// Normalized cross-correlation antara a(x, y) dan b(x + dx, y + dy).
double _ncc(
  _Plane a,
  _Plane b,
  int x0,
  int y0,
  int x1,
  int y1,
  int dx,
  int dy,
) {
  var n = 0;
  double sa = 0, sb = 0, saa = 0, sbb = 0, sab = 0;
  for (var y = y0; y < y1; y++) {
    final ra = y * a.w;
    final rb = (y + dy) * b.w + dx;
    for (var x = x0; x < x1; x++) {
      final va = a.data[ra + x];
      final vb = b.data[rb + x];
      sa += va;
      sb += vb;
      saa += va * va;
      sbb += vb * vb;
      sab += va * vb;
      n++;
    }
  }
  if (n == 0) return 0;
  final ma = sa / n;
  final mb = sb / n;
  final varA = saa / n - ma * ma;
  final varB = sbb / n - mb * mb;
  if (varA <= 1e-6 || varB <= 1e-6) return 0;
  final cov = sab / n - ma * mb;
  return cov / math.sqrt(varA * varB);
}
