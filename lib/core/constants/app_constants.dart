/// Constantes globales de l'application.
class AppConstants {
  AppConstants._();

  /// Nom affiche dans la headerBar (US#1 - critere #1).
  static const String appName = 'MIAGED';

  // --- Collections Firestore ---
  static const String usersCollection = 'users';
  static const String clothesCollection = 'clothes';
  static const String cartsCollection = 'carts';
  static const String cartItemsSubCollection = 'items';

  // --- Firebase Storage ---
  static const String clothesStoragePath = 'clothes';

  /// Categories possibles d'un vetement (US#3 / US#6).
  static const List<String> categories = <String>[
    'Haut',
    'Pantalon',
    'Short',
    'Robe',
    'Veste',
    'Chaussures',
    'Accessoire',
  ];

  /// Tailles possibles d'un vetement.
  static const List<String> sizes = <String>['XS', 'S', 'M', 'L', 'XL', 'XXL'];
}
