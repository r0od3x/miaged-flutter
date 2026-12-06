import 'dart:typed_data';

/// US#6 (partie IA) : deduit automatiquement la categorie d'un vetement
/// a partir de l'image uploadee.
///
/// L'interface est volontairement independante de l'implementation afin de
/// pouvoir brancher indifferemment un modele embarque (TensorFlow Lite) ou
/// une API de vision distante.
abstract class CategoryClassifier {
  /// Retourne la categorie detectee (une valeur de [AppConstants.categories])
  /// ou `null` si aucune categorie n'a pu etre determinee.
  Future<String?> classify(Uint8List imageBytes);
}

/// Implementation temporaire : aucune IA branchee.
///
/// Permet de developper les US#1 a US#5 puis de remplacer uniquement cette
/// classe par la vraie implementation.
class NoopCategoryClassifier implements CategoryClassifier {
  const NoopCategoryClassifier();

  @override
  Future<String?> classify(Uint8List imageBytes) async => null;
}
