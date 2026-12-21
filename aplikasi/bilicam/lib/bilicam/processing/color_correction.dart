// Langkah 5: pengurangan foto (buang cahaya ruangan) dan koreksi kartu putih.
//
// Dart murni (tanpa Flutter) supaya bisa diuji.
import 'dart:math' as math;

/// Warna dalam ruang linear (0..1).
class LinearRgb {
  const LinearRgb(this.r, this.g, this.b);
  final double r;
  final double g;
  final double b;

  double get luma => 0.2126 * r + 0.7152 * g + 0.0722 * b;
  double get maxChannel => math.max(r, math.max(g, b));
  double get minChannel => math.min(r, math.min(g, b));
}

/// Nilai sRGB 8-bit ke linear.
double srgbToLinear(int v) {
  final c = v / 255.0;
  return c <= 0.04045
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

/// Sisa cahaya torch saja: (foto bertorch) - (foto tanpa torch).
///
/// Hanya sah kalau exposure terkunci. White balance TIDAK bisa dikunci lewat
/// plugin camera, jadi hasilnya pendekatan.
LinearRgb subtractAmbient(LinearRgb torch, LinearRgb ambient) => LinearRgb(
  math.max(0, torch.r - ambient.r),
  math.max(0, torch.g - ambient.g),
  math.max(0, torch.b - ambient.b),
);

/// Reflektansi kulit relatif terhadap kartu putih (per kanal).
/// Membuang warna torch dan sebagian besar beda jarak.
LinearRgb relativeToCard(LinearRgb skin, LinearRgb card) =>
    LinearRgb(skin.r / card.r, skin.g / card.g, skin.b / card.b);
