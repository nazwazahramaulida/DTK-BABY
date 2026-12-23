// Langkah 6: ambil area kulit + kartu putih, lalu hitung fitur warna.
//
// Dart murni (tanpa Flutter) supaya bisa diuji.
import 'dart:math' as math;
import 'dart:typed_data';

import 'color_correction.dart';

/// Gambar RGB 8-bit, 3 byte per piksel.
class RgbImage {
  RgbImage(this.width, this.height, this.bytes)
    : assert(bytes.length == width * height * 3);
  final int width;
  final int height;
  final Uint8List bytes;
}

/// Kotak dalam porsi lebar/tinggi gambar (0..1).
class RegionBox {
  const RegionBox(this.left, this.top, this.width, this.height);
  final double left;
  final double top;
  final double width;
  final double height;

  /// Bagian tengah kotak (70%). Hanya ini yang dihitung, supaya kulit atau
  /// kartu yang agak meleset dari kotak panduan tetap terbaca benar.
  RegionBox get inner => RegionBox(
    left + width * 0.15,
    top + height * 0.15,
    width * 0.7,
    height * 0.7,
  );
}

/// Kulit di tengah. Sama dengan kotak panduan di layar.
const skinBox = RegionBox(0.30, 0.38, 0.40, 0.24);

/// Kartu putih matte di bawah, sengaja di luar area cek kualitas (tengah 60%).
const cardBox = RegionBox(0.30, 0.82, 0.40, 0.10);

class RegionStats {
  const RegionStats(this.mean, this.clipFraction);
  final LinearRgb mean;
  final double clipFraction;
}

/// Rata-rata linear satu kotak. Piksel jenuh (>= 250) tidak ikut dirata-rata.
RegionStats regionStats(RgbImage image, RegionBox box) {
  final lut = List<double>.generate(256, srgbToLinear, growable: false);
  final x0 = (box.left * image.width).round();
  final y0 = (box.top * image.height).round();
  final x1 = math.min(image.width, x0 + (box.width * image.width).round());
  final y1 = math.min(image.height, y0 + (box.height * image.height).round());

  var r = 0.0, g = 0.0, b = 0.0;
  var used = 0, total = 0;
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      final i = (y * image.width + x) * 3;
      final pr = image.bytes[i];
      final pg = image.bytes[i + 1];
      final pb = image.bytes[i + 2];
      total++;
      if (pr >= 250 || pg >= 250 || pb >= 250) continue;
      r += lut[pr];
      g += lut[pg];
      b += lut[pb];
      used++;
    }
  }
  final mean = used == 0
      ? const LinearRgb(0, 0, 0)
      : LinearRgb(r / used, g / used, b / used);
  return RegionStats(mean, total == 0 ? 1 : (total - used) / total);
}

/// Alasan area kulit/kartu tidak bisa dipakai.
enum FeatureIssue {
  cardGlare,
  cardTooDim,
  cardNotNeutral,
  skinGlare,
  skinTooDim,
  notSkin,
}

extension FeatureIssueText on FeatureIssue {
  String get message {
    switch (this) {
      case FeatureIssue.cardGlare:
        return 'Kartu putih silau. Miringkan HP sedikit.';
      case FeatureIssue.cardTooDim:
        return 'Kartu putih terlalu gelap. Dekatkan HP.';
      case FeatureIssue.cardNotNeutral:
        return 'Kartu putih tidak terdeteksi. Letakkan kartu putih matte di '
            'kotak bawah.';
      case FeatureIssue.skinGlare:
        return 'Kulit silau. Ubah sudut HP.';
      case FeatureIssue.skinTooDim:
        return 'Cahaya torch pada kulit terlalu lemah. Dekatkan HP.';
      case FeatureIssue.notSkin:
        return 'Kotak tengah sepertinya bukan kulit.';
    }
  }
}

class FeatureResult {
  const FeatureResult(this.features, this.issues, {this.photoFeatures});

  /// Fitur dari foto bertorch saja (tanpa pengurangan), untuk model yang
  /// dilatih dari foto tunggal seperti NeoJaundice.
  final Map<String, double>? photoFeatures;

  /// null kalau ada [issues].
  final Map<String, double>? features;
  final List<FeatureIssue> issues;
}

/// Urutan kolom fitur. Harus sama dengan tools/train_model.py.
const featureNames = [
  'refl_r',
  'refl_g',
  'refl_b',
  'log_rg',
  'log_bg',
  'lab_l',
  'lab_a',
  'lab_b',
];

// Ambang awal, BELUM dikalibrasi.
const _maxClip = 0.20;
const _minSignal = 0.02;
const _maxCardChannelRatio = 1.45;

/// Kartu putih harus jelas lebih terang dari kulit. Kalau tidak, isi kotak
/// bawah kemungkinan kain atau kulit, bukan kartu.
const _minCardToSkin = 1.15;

FeatureResult extractFeatures(RgbImage ambient, RgbImage torch) {
  final skinT = regionStats(torch, skinBox.inner);
  final skinA = regionStats(ambient, skinBox.inner);
  final cardT = regionStats(torch, cardBox.inner);
  final cardA = regionStats(ambient, cardBox.inner);

  final skin = subtractAmbient(skinT.mean, skinA.mean);
  final card = subtractAmbient(cardT.mean, cardA.mean);

  final issues = <FeatureIssue>[];
  if (cardT.clipFraction > _maxClip) {
    issues.add(FeatureIssue.cardGlare);
  } else if (card.minChannel < _minSignal) {
    issues.add(FeatureIssue.cardTooDim);
  } else if (cardT.mean.maxChannel / cardT.mean.minChannel >
          _maxCardChannelRatio ||
      cardT.mean.luma < skinT.mean.luma * _minCardToSkin) {
    issues.add(FeatureIssue.cardNotNeutral);
  }
  if (skinT.clipFraction > _maxClip) {
    issues.add(FeatureIssue.skinGlare);
  } else if (skin.minChannel < _minSignal / 2) {
    issues.add(FeatureIssue.skinTooDim);
  }
  if (issues.isNotEmpty) return FeatureResult(null, issues);

  final refl = relativeToCard(skin, card);
  if (refl.r <= refl.b) {
    return const FeatureResult(null, [FeatureIssue.notSkin]);
  }

  return FeatureResult(
    _features(refl),
    const [],
    photoFeatures: _features(relativeToCard(skinT.mean, cardT.mean)),
  );
}

Map<String, double> _features(LinearRgb refl) {
  final lab = linearRgbToLab(refl);
  return {
    'refl_r': refl.r,
    'refl_g': refl.g,
    'refl_b': refl.b,
    'log_rg': math.log(refl.r / refl.g),
    'log_bg': math.log(refl.b / refl.g),
    'lab_l': lab[0],
    'lab_a': lab[1],
    'lab_b': lab[2],
  };
}

/// CIE L*a*b* (D65). b* makin besar = makin kuning.
List<double> linearRgbToLab(LinearRgb c) {
  final x = (0.4124 * c.r + 0.3576 * c.g + 0.1805 * c.b) / 0.95047;
  final y = 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;
  final z = (0.0193 * c.r + 0.1192 * c.g + 0.9505 * c.b) / 1.08883;
  double f(double t) =>
      t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
  return [116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z))];
}
