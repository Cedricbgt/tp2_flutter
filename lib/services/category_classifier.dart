import 'package:flutter/foundation.dart';

import '../models/activity_category.dart';

/// Détermine la catégorie d'une activité à partir de sa photo (US#6).
abstract interface class CategoryClassifier {
  /// Retourne une valeur de [activityCategories].
  Future<String> classify(Uint8List imageBytes, String mimeType);
}
