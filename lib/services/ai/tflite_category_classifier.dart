import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../category_classifier.dart';
import 'imagenet_category_map.dart';

/// US#6 (partie IA) : classification embarquee de l'image d'un vetement.
///
/// Utilise MobileNet V1 quantifie (entree 224x224 uint8, sortie 1001 classes
/// ImageNet). La classe reconnue est ensuite traduite en categorie de
/// l'application via [ImagenetCategoryMap].
///
/// Le modele tourne entierement sur l'appareil : aucune donnee n'est envoyee
/// sur un serveur et aucune cle d'API n'est necessaire.
class TfliteCategoryClassifier implements CategoryClassifier {
  TfliteCategoryClassifier({
    this.modelAsset = 'assets/ml/mobilenet_v1_1.0_224_quant.tflite',
    this.labelsAsset = 'assets/ml/labels.txt',
    this.minimumConfidence = 0.10,
  });

  final String modelAsset;
  final String labelsAsset;

  /// En dessous de ce score, la prediction est jugee trop incertaine.
  final double minimumConfidence;

  /// Taille d'entree attendue par MobileNet V1 224.
  static const int _inputSize = 224;

  Interpreter? _interpreter;
  List<String>? _labels;

  /// Charge le modele et les libelles une seule fois.
  Future<void> _ensureLoaded() async {
    if (_interpreter != null && _labels != null) {
      return;
    }

    _interpreter ??= await Interpreter.fromAsset(modelAsset);

    if (_labels == null) {
      final String raw = await rootBundle.loadString(labelsAsset);
      _labels = raw
          .split('\n')
          .map((String l) => l.trim())
          .where((String l) => l.isNotEmpty)
          .toList();
    }
  }

  @override
  Future<String?> classify(Uint8List imageBytes) async {
    try {
      await _ensureLoaded();

      final Interpreter interpreter = _interpreter!;
      final List<String> labels = _labels!;

      final img.Image? decoded = img.decodeImage(imageBytes);
      if (decoded == null) {
        debugPrint('[IA] Image indecodable');
        return null;
      }

      final Uint8List input = _preprocess(decoded);

      // Sortie quantifiee : un score uint8 (0-255) par classe.
      final List<List<int>> output = <List<int>>[
        List<int>.filled(labels.length, 0),
      ];

      interpreter.run(input.reshape(<int>[1, _inputSize, _inputSize, 3]),
          output);

      return _bestCategory(output.first, labels);
    } catch (e) {
      // US#6 ne doit jamais faire planter l'application : en cas d'echec,
      // la categorie reste simplement indeterminee.
      debugPrint('[IA] Echec de la classification : $e');
      return null;
    }
  }

  /// Redimensionne en 224x224 et aplatit en RGB uint8.
  Uint8List _preprocess(img.Image source) {
    final img.Image resized = img.copyResize(
      source,
      width: _inputSize,
      height: _inputSize,
    );

    final Uint8List buffer = Uint8List(_inputSize * _inputSize * 3);
    int i = 0;

    for (int y = 0; y < _inputSize; y++) {
      for (int x = 0; x < _inputSize; x++) {
        final img.Pixel pixel = resized.getPixel(x, y);
        buffer[i++] = pixel.r.toInt();
        buffer[i++] = pixel.g.toInt();
        buffer[i++] = pixel.b.toInt();
      }
    }

    return buffer;
  }

  /// Parcourt les classes par score decroissant et retourne la premiere qui
  /// correspond a une categorie de vetement.
  ///
  /// Un simple "argmax" ne suffit pas : sur une photo de jean porte, la classe
  /// gagnante peut etre une classe non vestimentaire. On cherche donc la
  /// meilleure classe *qui soit un vetement*.
  String? _bestCategory(List<int> scores, List<String> labels) {
    final List<int> indexes = List<int>.generate(scores.length, (int i) => i)
      ..sort((int a, int b) => scores[b].compareTo(scores[a]));

    for (final int index in indexes.take(10)) {
      final double confidence = scores[index] / 255.0;
      if (confidence < minimumConfidence) {
        break;
      }

      if (index >= labels.length) {
        continue;
      }

      final String label = labels[index];
      final String? category = ImagenetCategoryMap.categoryFor(label);

      if (category != null) {
        debugPrint(
          '[IA] "$label" (${(confidence * 100).toStringAsFixed(1)}%) '
          '-> $category',
        );
        return category;
      }
    }

    debugPrint('[IA] Aucune classe vestimentaire reconnue');
    return null;
  }

  /// Libere le modele.
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
