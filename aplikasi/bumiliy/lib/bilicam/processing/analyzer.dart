// Dekode JPEG lalu jalankan ekstraksi fitur di isolate terpisah.
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:image/image.dart' as img;

import 'feature_extractor.dart';

Future<FeatureResult> analyzePair(Uint8List ambient, Uint8List torch) =>
    compute(_analyze, [ambient, torch]);

FeatureResult _analyze(List<Uint8List> pair) =>
    extractFeatures(_decode(pair[0]), _decode(pair[1]));

RgbImage _decode(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const FormatException('Foto tidak bisa dibaca.');
  // Putar sesuai EXIF supaya kotak panduan cocok dengan yang dilihat pengguna.
  var image = img.bakeOrientation(decoded);
  if (image.width > 480) {
    image = img.copyResize(
      image,
      width: 480,
      interpolation: img.Interpolation.average,
    );
  }
  final out = Uint8List(image.width * image.height * 3);
  for (final p in image) {
    final i = (p.y * image.width + p.x) * 3;
    out[i] = p.r.toInt();
    out[i + 1] = p.g.toInt();
    out[i + 2] = p.b.toInt();
  }
  return RgbImage(image.width, image.height, out);
}
