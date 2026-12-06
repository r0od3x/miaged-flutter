import 'package:material_ui/material_ui.dart';

/// Systeme de design de MIAGED (points "Design" du bareme).
///
/// Style neo-brutaliste : fond creme, traits noirs epais, ombres portees
/// nettes (sans flou), aplats de couleur vive et typographie grotesque.
/// Tous les ecrans consomment ces jetons, jamais des valeurs en dur.
class AppTheme {
  AppTheme._();

  // --- Couleurs ---------------------------------------------------------

  /// Fond creme de toutes les pages.
  static const Color canvas = Color(0xFFF3EDE7);

  /// Noir d'encre : texte, bordures et ombres.
  static const Color ink = Color(0xFF121212);

  /// Surfaces posees sur le fond (cartes, champs).
  static const Color surface = Color(0xFFFFFFFF);

  /// Jaune electrique : accent principal, element actif.
  static const Color yellow = Color(0xFFFFE14D);

  /// Rose : appels a l'action.
  static const Color pink = Color(0xFFF6A5DC);

  /// Menthe : confirmations.
  static const Color mint = Color(0xFFA8E6CF);

  /// Rouge : erreurs et suppressions.
  static const Color danger = Color(0xFFFF5A4D);

  /// Texte secondaire.
  static const Color muted = Color(0xFF6B6B6B);

  /// Conserve pour compatibilite : couleur d'accent historique.
  static const Color primary = ink;
  static const Color accent = pink;
  static const Color background = canvas;

  // --- Traits, rayons et ombres -----------------------------------------

  static const double borderWidth = 2.5;
  static const double radius = 16;
  static const double radiusSmall = 12;
  static const double pill = 999;

  static const BorderSide side = BorderSide(color: ink, width: borderWidth);
  static Border get border => Border.fromBorderSide(side);

  /// Ombre portee nette, sans flou : signature du style.
  static List<BoxShadow> shadow({double dx = 4, double dy = 4}) {
    return <BoxShadow>[
      BoxShadow(color: ink, offset: Offset(dx, dy)),
    ];
  }

  // --- Typographie ------------------------------------------------------

  static const String displayFamily = 'ArchivoBlack';
  static const String bodyFamily = 'Archivo';

  /// Archivo est une police variable : le poids se pilote par l'axe `wght`,
  /// `fontWeight` seul n'aurait aucun effet.
  static List<FontVariation> weight(double value) {
    return <FontVariation>[FontVariation('wght', value)];
  }

  /// Grand titre d'ecran.
  static const TextStyle display = TextStyle(
    fontFamily: displayFamily,
    fontSize: 30,
    height: 1.05,
    letterSpacing: -0.6,
    color: ink,
  );

  static const TextStyle h1 = TextStyle(
    fontFamily: displayFamily,
    fontSize: 22,
    height: 1.15,
    letterSpacing: -0.3,
    color: ink,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: displayFamily,
    fontSize: 16,
    height: 1.2,
    color: ink,
  );

  static TextStyle get body => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 15,
        height: 1.4,
        color: ink,
        fontVariations: weight(400),
      );

  static TextStyle get bodyMuted => body.copyWith(color: muted);

  static TextStyle get bodyStrong => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 15,
        height: 1.35,
        color: ink,
        fontVariations: weight(650),
      );

  /// Petite etiquette en capitales (libelles de champs, categories).
  static TextStyle get label => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 11.5,
        height: 1.2,
        letterSpacing: 1.1,
        color: ink,
        fontVariations: weight(700),
      );

  /// Prix et montants.
  static const TextStyle price = TextStyle(
    fontFamily: displayFamily,
    fontSize: 17,
    color: ink,
  );

  static TextStyle get button => TextStyle(
        fontFamily: bodyFamily,
        fontSize: 15,
        letterSpacing: 0.3,
        color: ink,
        fontVariations: weight(750),
      );

  // --- ThemeData --------------------------------------------------------

  static ThemeData get light {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: yellow,
      primary: ink,
      onPrimary: Colors.white,
      secondary: pink,
      onSecondary: ink,
      surface: surface,
      onSurface: ink,
      error: danger,
      onError: ink,
    );

    OutlineInputBorder inputBorder([Color color = ink]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusSmall),
        borderSide: BorderSide(color: color, width: borderWidth),
      );
    }

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      fontFamily: bodyFamily,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,

      textTheme: TextTheme(
        displayMedium: display,
        headlineSmall: h1,
        titleMedium: h2,
        bodyMedium: body,
        labelLarge: button,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: h1,
        shape: const Border(bottom: side),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        border: inputBorder(),
        enabledBorder: inputBorder(),
        focusedBorder: inputBorder(),
        disabledBorder: inputBorder(muted),
        errorBorder: inputBorder(danger),
        focusedErrorBorder: inputBorder(danger),
        labelStyle: label.copyWith(color: muted),
        floatingLabelStyle: label.copyWith(color: ink),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        errorStyle: TextStyle(
          fontFamily: bodyFamily,
          fontSize: 12,
          color: danger,
          fontVariations: weight(650),
        ),
      ),

      // Les boutons portent leur ombre via `BrutalButton` ; ici on neutralise
      // l'elevation Material pour ne garder que le trait et l'aplat.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: yellow,
          foregroundColor: ink,
          disabledBackgroundColor: const Color(0xFFE2DCD6),
          disabledForegroundColor: muted,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(double.infinity, 54),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          textStyle: button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSmall),
            side: side,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: surface,
          foregroundColor: ink,
          elevation: 0,
          minimumSize: const Size(double.infinity, 54),
          textStyle: button,
          side: side,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSmall),
          ),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: TextStyle(
          fontFamily: bodyFamily,
          fontSize: 14,
          color: Colors.white,
          fontVariations: weight(600),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          side: const BorderSide(color: ink, width: borderWidth),
        ),
      ),

      dividerTheme: const DividerThemeData(color: ink, thickness: 1.5),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: ink),
    );
  }
}
