import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../processing/bilirubin_estimator.dart';

/// null kalau belum ada model di assets/model/ atau filenya rusak.
Future<LinearBiliModel?> loadModel() async {
  try {
    final text = await rootBundle.loadString(
      'assets/model/bilirubin_model.json',
    );
    return LinearBiliModel.fromJson(text);
  } catch (e) {
    debugPrint('Model tidak dimuat: $e');
    return null;
  }
}
