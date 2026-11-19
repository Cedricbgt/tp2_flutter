import 'package:flutter_test/flutter_test.dart';
import 'package:miaged/models/activity_category.dart';
import 'package:miaged/services/local_category_classifier.dart';

({String label, double confidence}) l(String label, double confidence) =>
    (label: label, confidence: confidence);

void main() {
  group('categoryFromLabels', () {
    test('une pizza est classée en Cuisine', () {
      expect(categoryFromLabels([l('Food', 0.9), l('Pizza', 0.8)]), 'Cuisine');
    });

    test('les confiances sont additionnées par catégorie', () {
      // Nature : 0.5 + 0.45 = 0.95 > Sport : 0.7
      final labels = [l('Tree', 0.5), l('Mountain', 0.45), l('Bicycle', 0.7)];
      expect(categoryFromLabels(labels), 'Nature');
    });

    test('retourne null si aucune étiquette connue', () {
      expect(categoryFromLabels([l('Person', 0.95), l('Smile', 0.9)]), isNull);
    });

    test('retourne null si la confiance est trop faible', () {
      expect(categoryFromLabels([l('Guitar', 0.45)]), isNull);
      expect(categoryFromLabels([l('Guitar', 0.45)], minScore: 0.4), 'Musique');
    });

    test('toutes les catégories de la table existent', () {
      for (final category in labelCategories.values.toSet()) {
        expect(activityCategories, contains(category));
      }
    });
  });
}
