// Format data latih (CSV). Dart murni supaya bisa diuji.
import 'feature_extractor.dart';

final csvHeader = [
  'timestamp',
  'baby_id',
  'age_hours',
  'device',
  'method',
  'reference_mg_dl',
  ...featureNames,
].join(',');

String _clean(String s) => s.replaceAll(RegExp(r'[,\r\n"]'), ' ').trim();

String csvRow({
  required DateTime time,
  required String babyId,
  required int ageHours,
  required String device,
  required String method,
  required double referenceMgDl,
  required Map<String, double> features,
}) => [
  time.toIso8601String(),
  _clean(babyId),
  '$ageHours',
  _clean(device),
  _clean(method),
  '$referenceMgDl',
  for (final name in featureNames) features[name]!.toStringAsFixed(6),
].join(',');
