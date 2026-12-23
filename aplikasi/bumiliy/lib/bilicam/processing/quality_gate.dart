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
  /// Ketajaman tepi minimum. Sengaja rendah: yang dihitung rata-rata warna,
  /// jadi buram sedikit tidak mengubah hasil. Yang ditolak hanya buram parah.
  final double minBlurScore;

  /// Rata-rata luma (0-255) minimum untuk foto bertorch.
  final double minMeanLuma;

  /// Kanal RGB >= [clipLevel] dihitung "silau/jenuh".
  final int clipLevel;

  /// Maksimum porsi piksel jenuh pada foto bertorch (0-1).
  final double maxClipFraction;

  /// Maksimum pergeseran antar foto, sebagai porsi lebar gambar (0-1).
  final double maxShiftFraction;

  /// Korelasi minimum antara tepi foto 1 dan foto 2 (-1..1). 0 = tidak
  /// dipakai. Kulit bayi mulus, jadi korelasi rendah belum tentu bergerak.
  final double minCorrelation;

  /// Minimum kenaikan rata-rata luma akibat torch (foto 2 - foto 1).
  final double minTorchDelta;

  /// Porsi bagian tengah frame yang dianalisis (0-1).
  final double roiFraction;

  /// Lebar gambar saat dianalisis (piksel). Kecil = cepat di HP low-end.
  final int analysisWidth;

  const QualityThresholds({
    this.minBlurScore = 4,
    this.minMeanLuma = 40,
    this.clipLevel = 250,
    this.maxClipFraction = 0.20,
    this.maxShiftFraction = 0.05,
    this.minCorrelation = 0,
    this.minTorchDelta = 5,
    this.roiFraction = 0.6,
    this.analysisWidth = 320,
  });

  /// Lebih ketat, untuk perhitungan yang mengurangkan foto 1 dari foto 2
  /// (model dua foto dan pengumpulan data latih). Kedua foto harus berimpit.
  const QualityThresholds.pair()
    : this(maxShiftFraction: 0.02, minCorrelation: 0.30);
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
  // Kulit bayi mulus dan hampir tidak punya tepi, jadi ketajaman dan gerak
  // diukur di area yang juga memuat tepi kartu putih.
  final edges = _edgeArea(tor.luma.w, tor.luma.h);
  final blur = _edgeSharpness(tor.luma, edges);
  final clip = _clipFraction(tor.maxChannel, tor.luma.w, roi, t.clipLevel);

  // Gerak: bandingkan peta tepi (gradien) di resolusi setengah. Peta tepi
  // tidak peka terhadap beda kecerahan antara foto tanpa dan dengan torch.
  final gA = _gradient(_downscale2(amb.luma));
  final gB = _gradient(_downscale2(tor.luma));
  final shift = _bestShift(gA, gB, _edgeArea(gA.w, gA.h), 10);
  final shiftMag = math.sqrt(
    (shift.dx * shift.dx + shift.dy * shift.dy).toDouble(),
  );
  final shiftFraction = shiftMag / gA.w;

  final issues = <QualityIssue>[];
  if (blur < t.minBlurScore) issues.add(QualityIssue.blurry);
  if (meanB < t.minMeanLuma) issues.add(QualityIssue.tooDark);
  if (clip > t.maxClipFraction) issues.add(QualityIssue.glare);
  // Pergeseran hanya dipercaya kalau kedua peta tepinya memang mirip.
  final moved = shift.corr >= 0.30 && shiftFraction > t.maxShiftFraction;
  if (moved || shift.corr < t.minCorrelation) {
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

/// Dari kotak kulit sampai bawah kartu putih.
_Roi _edgeArea(int w, int h) => _Roi(
  (0.12 * w).round(),
  (0.35 * h).round(),
  (0.88 * w).round(),
  (0.97 * h).round(),
);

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

/// Kuatnya tepi paling tajam: persentil 99,5 dari |Laplacian|.
double _edgeSharpness(_Plane p, _Roi r) {
  final x0 = math.max(r.x0, 1);
  final y0 = math.max(r.y0, 1);
  final x1 = math.min(r.x1, p.w - 1);
  final y1 = math.min(r.y1, p.h - 1);
  final values = <double>[];
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      final i = y * p.w + x;
      values.add(
        (p.data[i - 1] +
                p.data[i + 1] +
                p.data[i - p.w] +
                p.data[i + p.w] -
                4 * p.data[i])
            .abs(),
      );
    }
  }
  if (values.isEmpty) return 0;
  values.sort();
  return values[(values.length * 0.995).floor()];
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
_Shift _bestShift(_Plane a, _Plane b, _Roi roi, int radius) {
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
  // Satu dari dua piksel sudah cukup, dan empat kali lebih cepat.
  for (var y = y0; y < y1; y += 2) {
    final ra = y * a.w;
    final rb = (y + dy) * b.w + dx;
    for (var x = x0; x < x1; x += 2) {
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
