/// Fabrique du classifieur IA (US#6).
///
/// `tflite_flutter` repose sur `dart:ffi` et ne compile pas pour le web :
/// l'import conditionnel permet de conserver une version web fonctionnelle
/// (sans detection automatique) tout en utilisant le modele embarque sur
/// mobile et desktop.
library;

export 'classifier_factory_stub.dart'
    if (dart.library.io) 'classifier_factory_io.dart';
