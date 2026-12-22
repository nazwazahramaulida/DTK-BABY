import 'dart:io';
import 'dart:typed_data';

import 'package:bumiliy/bilicam/models/bilicam_result.dart';
import 'package:bumiliy/bilicam/processing/bilirubin_estimator.dart';
import 'package:bumiliy/bilicam/processing/feature_extractor.dart';
import 'package:bumiliy/bilicam/processing/sample_csv.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gambar sintetis: kulit di seluruh frame, kartu di kotak bawah.
RgbImage frame(List<int> skin, List<int> card) {
  const w = 100, h = 100;
  final bytes = Uint8List(w * h * 3);
  for (var y = 0; y < h; y++) {
    final c = y >= 80 ? card : skin;
    for (var x = 0; x < w; x++) {
      bytes.setRange((y * w + x) * 3, (y * w + x) * 3 + 3, c);
    }
  }
  return RgbImage(w, h, bytes);
}

const dark = [0, 0, 0];

void main() {
  test('reflektansi kulit relatif kartu', () {
    final r = extractFeatures(
      frame(dark, dark),
      frame([180, 130, 100], [200, 200, 200]),
    );
    expect(r.issues.length, 0);
    expect(r.features!['refl_r']!, closeTo(0.790, 0.005));
    expect(r.features!['refl_b']!, closeTo(0.220, 0.005));
  });

  test('file model bawaan bisa dibaca dan dipakai', () {
    final m = LinearBiliModel.fromJson(
      File('assets/model/bilirubin_model.json').readAsStringSync(),
    );
    expect(m.usesSinglePhoto, isTrue);
    final f = extractFeatures(
      frame(dark, dark),
      frame([180, 130, 100], [200, 200, 200]),
    ).photoFeatures!;
    expect(m.features.every(f.containsKey), isTrue);
  });

  test('kulit lebih kuning menaikkan b*', () {
    double labB(List<int> skin) => extractFeatures(
      frame(dark, dark),
      frame(skin, [200, 200, 200]),
    ).features!['lab_b']!;
    expect(labB([180, 140, 80]) > labB([180, 140, 120]), isTrue);
  });

  test('tanpa kartu ditolak', () {
    final r = extractFeatures(
      frame(dark, dark),
      frame([180, 130, 100], [180, 130, 100]),
    );
    expect(r.features, isNull);
    expect(r.issues.first, FeatureIssue.cardNotNeutral);
  });

  test('torch tidak menambah cahaya ditolak', () {
    final same = frame([180, 130, 100], [200, 200, 200]);
    final r = extractFeatures(same, same);
    expect(r.features, isNull);
    expect(r.issues.first, FeatureIssue.cardTooDim);
  });

  test('tanpa model tidak ada angka', () {
    final e = estimateBilirubin(null, {});
    expect(e.status, EstimateStatus.noModel);
    expect(e.mgDl, isNull);
  });

  test('model dipakai, dan menolak data di luar jangkauan', () {
    final m = LinearBiliModel.fromJson(
      '{"features":["lab_b"],"means":[20],"scales":[5],"weights":[2],'
      '"intercept":10,"mae_mg_dl":1.5,"babies":60,"device":"x"}',
    );
    expect(m.estimate({'lab_b': 25}).mgDl!, closeTo(12, 1e-9));
    expect(m.estimate({'lab_b': 60}).status, EstimateStatus.outOfRange);
  });

  test('baris CSV sejajar dengan header', () {
    final row = csvRow(
      time: DateTime(2026),
      babyId: 'A,1',
      ageHours: 48,
      device: 'HP',
      method: 'TSB',
      referenceMgDl: 9.5,
      features: {for (final n in featureNames) n: 0.5},
    );
    expect(row.split(',').length, csvHeader.split(',').length);
  });
}
