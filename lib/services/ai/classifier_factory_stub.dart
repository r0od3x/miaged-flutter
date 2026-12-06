import '../category_classifier.dart';

/// Version web : `tflite_flutter` n'y est pas disponible, la categorie reste
/// donc indeterminee et le champ l'indique a l'utilisateur.
CategoryClassifier createCategoryClassifier() => const NoopCategoryClassifier();
