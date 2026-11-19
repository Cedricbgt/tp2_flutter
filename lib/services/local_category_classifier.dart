import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:path_provider/path_provider.dart';

import 'category_classifier.dart';

/// Correspondance entre les étiquettes du modèle ML Kit (en anglais, voir
/// https://developers.google.com/ml-kit/vision/image-labeling/label-map)
/// et nos catégories d'activités. Les étiquettes absentes sont ignorées.
const labelCategories = <String, String>{
  // Cuisine
  'Food': 'Cuisine', 'Pizza': 'Cuisine', 'Cake': 'Cuisine',
  'Cookie': 'Cuisine', 'Bread': 'Cuisine', 'Dessert': 'Cuisine',
  'Bento': 'Cuisine', 'Fast food': 'Cuisine', 'Cuisine': 'Cuisine',
  'Hot dog': 'Cuisine', 'Pho': 'Cuisine', 'Vegetable': 'Cuisine',
  'Fruit': 'Cuisine', 'Kitchen': 'Cuisine', 'Cooking': 'Cuisine',
  'Tableware': 'Cuisine', 'Dishware': 'Cuisine', 'Cutlery': 'Cuisine',
  'Bakery': 'Cuisine', 'Wine': 'Cuisine', 'Coffee': 'Cuisine',
  'Cup': 'Cuisine', 'Restaurant': 'Cuisine', 'Meal': 'Cuisine',
  // Sport
  'Sports': 'Sport', 'Team': 'Sport', 'Ball': 'Sport', 'Racing': 'Sport',
  'Surfboard': 'Sport', 'Skateboard': 'Sport', 'Skiing': 'Sport',
  'Bicycle': 'Sport', 'Cycling': 'Sport', 'Running': 'Sport',
  'Swimming': 'Sport', 'Swimwear': 'Sport', 'Stadium': 'Sport',
  'Muscle': 'Sport', 'Climbing': 'Sport', 'Rugby': 'Sport',
  'Soccer': 'Sport', 'Tennis': 'Sport', 'Basketball': 'Sport',
  'Gym': 'Sport', 'Helmet': 'Sport', 'Kayak': 'Sport', 'Surfing': 'Sport',
  // Shopping
  'Shoe': 'Shopping', 'Bag': 'Shopping', 'Handbag': 'Shopping',
  'Jacket': 'Shopping', 'Jeans': 'Shopping', 'Dress': 'Shopping',
  'Shorts': 'Shopping', 'Sunglasses': 'Shopping', 'Watch': 'Shopping',
  'Jewelry': 'Shopping', 'Necklace': 'Shopping', 'Earrings': 'Shopping',
  'Shopping': 'Shopping', 'Store': 'Shopping', 'Market': 'Shopping',
  'Hat': 'Shopping', 'Cap': 'Shopping', 'Clothing': 'Shopping',
  // Culture
  'Museum': 'Culture', 'Painting': 'Culture', 'Art': 'Culture',
  'Sculpture': 'Culture', 'Statue': 'Culture', 'Monument': 'Culture',
  'Castle': 'Culture', 'Church': 'Culture', 'Temple': 'Culture',
  'Tower': 'Culture', 'Bridge': 'Culture', 'Book': 'Culture',
  'Comics': 'Culture', 'Poster': 'Culture', 'Cathedral': 'Culture',
  'Theatre': 'Culture', 'Ruins': 'Culture', 'Building': 'Culture',
  // Nature
  'Sky': 'Nature', 'Tree': 'Nature', 'Plant': 'Nature', 'Flower': 'Nature',
  'Mountain': 'Nature', 'Lake': 'Nature', 'River': 'Nature',
  'Beach': 'Nature', 'Sea': 'Nature', 'Forest': 'Nature',
  'Waterfall': 'Nature', 'Iceberg': 'Nature', 'Glacier': 'Nature',
  'Garden': 'Nature', 'Grass': 'Nature', 'Field': 'Nature',
  'Rock': 'Nature', 'Cliff': 'Nature', 'Canyon': 'Nature',
  'Bonfire': 'Nature', 'Himalayan': 'Nature', 'Sunset': 'Nature',
  'Dog': 'Nature', 'Bird': 'Nature', 'Horse': 'Nature', 'Camping': 'Nature',
  // Musique
  'Musical instrument': 'Musique', 'Guitar': 'Musique', 'Piano': 'Musique',
  'Drum': 'Musique', 'Violin': 'Musique', 'Concert': 'Musique',
  'Musician': 'Musique', 'Microphone': 'Musique', 'Headphones': 'Musique',
  'Stage': 'Musique', 'Song': 'Musique', 'Music': 'Musique',
  // Bien-être
  'Spa': 'Bien-être', 'Yoga': 'Bien-être', 'Massage': 'Bien-être',
  'Bathtub': 'Bien-être', 'Sauna': 'Bien-être', 'Pool': 'Bien-être',
  'Candle': 'Bien-être', 'Relaxation': 'Bien-être', 'Meditation': 'Bien-être',
  'Cosmetics': 'Bien-être', 'Nail': 'Bien-être', 'Towel': 'Bien-être',
};

/// Choisit la catégorie à partir des étiquettes détectées : les confiances
/// des étiquettes connues sont additionnées par catégorie, et la meilleure
/// catégorie est retenue si son score atteint [minScore].
///
/// Retourne `null` si aucune catégorie n'est assez sûre.
@visibleForTesting
String? categoryFromLabels(
  Iterable<({String label, double confidence})> labels, {
  double minScore = 0.6,
}) {
  final scores = <String, double>{};
  for (final l in labels) {
    final category = labelCategories[l.label];
    if (category == null) continue;
    scores[category] = (scores[category] ?? 0) + l.confidence;
  }
  if (scores.isEmpty) return null;
  final best = scores.entries.reduce((a, b) => a.value >= b.value ? a : b);
  return best.value >= minScore ? best.key : null;
}

/// Classification locale, sur le téléphone, avec le modèle de base de
/// Google ML Kit : pas de réseau ni de quota, mais il ne reconnaît que des
/// objets (pas des scènes), donc il est moins fin que Gemini.
///
/// Fonctionne uniquement sur Android et iOS.
class LocalCategoryClassifier implements CategoryClassifier {
  LocalCategoryClassifier({this.minScore = 0.6});

  /// Score minimal (somme des confiances) pour accepter une catégorie.
  final double minScore;
  final _labeler = ImageLabeler(
    options: ImageLabelerOptions(confidenceThreshold: 0.4),
  );

  /// Retourne la catégorie détectée, ou `null` si le modèle n'est pas sûr.
  Future<String?> tryClassify(Uint8List imageBytes, String mimeType) async {
    // ML Kit lit un fichier : on écrit l'image dans le dossier temporaire.
    final dir = await getTemporaryDirectory();
    final extension = mimeType.split('/').last;
    final file = File('${dir.path}/classify_input.$extension');
    await file.writeAsBytes(imageBytes, flush: true);

    final labels = await _labeler.processImage(InputImage.fromFile(file));
    debugPrint(
      'Étiquettes ML Kit : '
      '${labels.map((l) => '${l.label} ${l.confidence.toStringAsFixed(2)}').join(', ')}',
    );
    return categoryFromLabels(
      labels.map((l) => (label: l.label, confidence: l.confidence)),
      minScore: minScore,
    );
  }

  @override
  Future<String> classify(Uint8List imageBytes, String mimeType) async =>
      await tryClassify(imageBytes, mimeType) ?? 'Autre';

  Future<void> close() => _labeler.close();
}

/// Essaie d'abord le modèle local (instantané, hors ligne) et ne fait appel
/// à Gemini que si le modèle local n'est pas assez sûr de lui.
class HybridCategoryClassifier implements CategoryClassifier {
  HybridCategoryClassifier({required this.local, required this.remote});

  final LocalCategoryClassifier local;
  final CategoryClassifier remote;

  @override
  Future<String> classify(Uint8List imageBytes, String mimeType) async {
    String? localCategory;
    try {
      localCategory = await local.tryClassify(imageBytes, mimeType);
    } catch (e) {
      debugPrint('Échec de la classification locale : $e');
    }
    if (localCategory != null) {
      debugPrint('Catégorie trouvée en local : $localCategory');
      return localCategory;
    }

    debugPrint('Modèle local pas assez sûr, appel de Gemini');
    return remote.classify(imageBytes, mimeType);
  }
}
