// Langkah 7: model estimasi bilirubin.
//
// TIDAK ADA koefisien bawaan. Model hanya boleh dibuat dari data berpasangan
// foto + TcB/TSB (lihat tools/train_model.py).
import 'dart:convert';

import '../models/bilicam_result.dart';

/// Regresi linear atas fitur yang sudah distandarkan.
class LinearBiliModel {
  LinearBiliModel({
    required this.features,
    required this.means,
    required this.scales,
    required this.weights,
    required this.intercept,
    required this.maeMgDl,
    required this.babies,
    required this.device,
    this.usesSinglePhoto = false,
  });

  /// true: model memakai fitur foto tunggal, bukan selisih torch.
  final bool usesSinglePhoto;

  final List<String> features;
  final List<double> means;
  final List<double> scales;
  final List<double> weights;
  final double intercept;

  /// Rata-rata galat absolut pada validasi leave-one-baby-out.
  final double maeMgDl;
  final int babies;
  final String device;

  /// Lempar [FormatException] kalau file model rusak.
  factory LinearBiliModel.fromJson(String source) {
    try {
      final j = jsonDecode(source) as Map<String, dynamic>;
      List<double> nums(String key) =>
          (j[key] as List).map((v) => (v as num).toDouble()).toList();
      final model = LinearBiliModel(
        features: (j['features'] as List).cast<String>().toList(),
        means: nums('means'),
        scales: nums('scales'),
        weights: nums('weights'),
        intercept: (j['intercept'] as num).toDouble(),
        maeMgDl: (j['mae_mg_dl'] as num).toDouble(),
        babies: (j['babies'] as num).toInt(),
        device: j['device'] as String,
        usesSinglePhoto: j['input'] == 'foto',
      );
      final n = model.features.length;
      if (n == 0 ||
          model.means.length != n ||
          model.scales.length != n ||
          model.weights.length != n ||
          model.scales.any((s) => s <= 0)) {
        throw const FormatException('Ukuran koefisien model tidak cocok.');
      }
      return model;
    } on TypeError {
      throw const FormatException('Isi file model tidak sesuai format.');
    }
  }

  BiliEstimate estimate(Map<String, double> input) {
    var sum = intercept;
    for (var i = 0; i < features.length; i++) {
      final value = input[features[i]];
      if (value == null) {
        return const BiliEstimate.unavailable(EstimateStatus.outOfRange);
      }
      final z = (value - means[i]) / scales[i];
      // Jauh dari data latih: jangan menebak.
      if (!z.isFinite || z.abs() > 3) {
        return const BiliEstimate.unavailable(EstimateStatus.outOfRange);
      }
      sum += weights[i] * z;
    }
    if (!sum.isFinite || sum < 0 || sum > 40) {
      return const BiliEstimate.unavailable(EstimateStatus.outOfRange);
    }
    return BiliEstimate(sum, maeMgDl);
  }
}

BiliEstimate estimateBilirubin(
  LinearBiliModel? model,
  Map<String, double> features,
) =>
    model?.estimate(features) ??
    const BiliEstimate.unavailable(EstimateStatus.noModel);
