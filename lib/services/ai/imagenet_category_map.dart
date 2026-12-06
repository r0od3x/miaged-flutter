import '../../core/constants/app_constants.dart';

/// Table de correspondance entre les classes ImageNet reconnues par MobileNet
/// et les categories de vetements de l'application (US#6).
///
/// MobileNet est entraine sur ImageNet, qui ne connait pas les categories du
/// TP : on retient donc, parmi les 1001 classes, celles qui correspondent a un
/// vetement et on les regroupe.
///
/// Attention : ImageNet contient deux classes nommees "Cardigan" / "cardigan".
/// Celle avec une majuscule est une race de chien (Cardigan Welsh Corgi), pas
/// un gilet. Les cles de cette table sont donc sensibles a la casse.
class ImagenetCategoryMap {
  ImagenetCategoryMap._();

  static const String haut = 'Haut';
  static const String pantalon = 'Pantalon';
  static const String short = 'Short';
  static const String robe = 'Robe';
  static const String veste = 'Veste';
  static const String chaussures = 'Chaussures';
  static const String accessoire = 'Accessoire';

  /// Classe ImageNet (libelle exact du fichier labels.txt) -> categorie.
  static const Map<String, String> labelToCategory = <String, String>{
    // Hauts
    'jersey': haut,
    'sweatshirt': haut,
    'cardigan': haut, // minuscule : le vetement
    'brassiere': haut,
    'bikini': haut,

    // Bas
    'jean': pantalon,
    'swimming trunks': short,
    'miniskirt': robe,
    'overskirt': robe,
    'hoopskirt': robe,

    // Robes et tenues longues
    'gown': robe,
    'academic gown': robe,
    'abaya': robe,
    'kimono': robe,
    'sarong': robe,

    // Vestes et manteaux
    'fur coat': veste,
    'trench coat': veste,
    'lab coat': veste,
    'cloak': veste,
    'poncho': veste,
    'suit': veste,
    'bulletproof vest': veste,
    'military uniform': veste,
    'vestment': veste,

    // Chaussures
    'running shoe': chaussures,
    'sandal': chaussures,
    'clog': chaussures,
    'cowboy boot': chaussures,
    'Loafer': chaussures,

    // Accessoires
    'bow tie': accessoire,
    'bolo tie': accessoire,
    'Windsor tie': accessoire,
    'cowboy hat': accessoire,
    'sombrero': accessoire,
    'bathing cap': accessoire,
    'shower cap': accessoire,
    'sock': accessoire,
    'stole': accessoire,
    'apron': accessoire,
    'mitten': accessoire,
    'backpack': accessoire,
    'purse': accessoire,
    'sunglasses': accessoire,
  };

  /// Categorie correspondant a une classe ImageNet, ou `null` si la classe
  /// detectee n'est pas un vetement (un chien, une voiture, ...).
  static String? categoryFor(String label) => labelToCategory[label];

  /// Verifie que toutes les categories produites font bien partie de la liste
  /// officielle de l'application. Utilise par les tests.
  static bool get isConsistent {
    return labelToCategory.values
        .every((String c) => AppConstants.categories.contains(c));
  }
}
