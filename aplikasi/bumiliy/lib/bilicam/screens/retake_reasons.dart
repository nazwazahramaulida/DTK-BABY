import '../models/bilicam_result.dart';
import '../processing/feature_extractor.dart';
import '../processing/quality_gate.dart';

/// (judul, cara memperbaiki) untuk layar "Fotonya perlu diulang".
typedef RetakeReason = (String, String);

RetakeReason _quality(QualityIssue issue) => switch (issue) {
  QualityIssue.blurry => (
    'Foto buram',
    'Tahan HP lebih stabil, jarak 10–15 cm.',
  ),
  QualityIssue.tooDark => ('Foto terlalu gelap', 'Dekatkan HP ke kulit.'),
  QualityIssue.glare => (
    'Ada pantulan cahaya',
    'Miringkan HP sedikit supaya senter tidak memantul.',
  ),
  QualityIssue.motion => (
    'HP atau bayi bergerak',
    'Tahan tetap diam sampai dua foto selesai.',
  ),
  QualityIssue.weakTorchSignal => (
    'Cahaya senter kurang terlihat',
    'Dekatkan HP atau kurangi cahaya ruangan.',
  ),
};

RetakeReason _feature(FeatureIssue issue) => switch (issue) {
  FeatureIssue.cardGlare => ('Kartu putih silau', 'Miringkan HP sedikit.'),
  FeatureIssue.cardTooDim => ('Kartu putih terlalu gelap', 'Dekatkan HP.'),
  FeatureIssue.cardNotNeutral => (
    'Kartu putih tidak terlihat',
    'Geser kartu sampai masuk ke kotak bawah.',
  ),
  FeatureIssue.skinGlare => ('Kulit silau', 'Ubah sudut HP sedikit.'),
  FeatureIssue.skinTooDim => (
    'Cahaya di kulit terlalu lemah',
    'Dekatkan HP ke kulit.',
  ),
  FeatureIssue.notSkin => (
    'Kulit tidak terlihat',
    'Pastikan kotak atas berisi kulit bayi, bukan baju atau selimut.',
  ),
};

List<RetakeReason> retakeReasons({
  Iterable<QualityIssue> quality = const [],
  Iterable<FeatureIssue> features = const [],
  EstimateStatus? status,
}) {
  final reasons = [
    for (final i in quality) _quality(i),
    for (final i in features) _feature(i),
  ];
  if (reasons.isNotEmpty) return reasons;
  return [
    if (status == EstimateStatus.noModel)
      (
        'Model hitung tidak ditemukan',
        'Pasang ulang aplikasi. Foto ulang tidak akan membantu.',
      )
    else
      (
        'Warna foto di luar jangkauan',
        'Coba di ruangan dengan cahaya lain dan bagian kulit yang rata, '
            'misalnya dada.',
      ),
  ];
}
