import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:miaged/core/constants/app_constants.dart';
import 'package:miaged/services/ai/imagenet_category_map.dart';

void main() {
  group('US#6 - correspondance ImageNet -> categories', () {
    test('toutes les categories produites existent dans l application', () {
      expect(ImagenetCategoryMap.isConsistent, isTrue);

      for (final String category
          in ImagenetCategoryMap.labelToCategory.values) {
        expect(AppConstants.categories, contains(category));
      }
    });

    test('les classes mappees existent dans le fichier de labels du modele',
        () {
      final File labelsFile = File('assets/ml/labels.txt');
      expect(labelsFile.existsSync(), isTrue,
          reason: 'assets/ml/labels.txt doit etre livre avec le modele');

      final Set<String> labels = labelsFile
          .readAsLinesSync()
          .map((String l) => l.trim())
          .where((String l) => l.isNotEmpty)
          .toSet();

      for (final String label in ImagenetCategoryMap.labelToCategory.keys) {
        expect(labels, contains(label),
            reason: '"$label" est absent de labels.txt');
      }
    });

    test('quelques traductions attendues', () {
      expect(ImagenetCategoryMap.categoryFor('jean'), 'Pantalon');
      expect(ImagenetCategoryMap.categoryFor('jersey'), 'Haut');
      expect(ImagenetCategoryMap.categoryFor('running shoe'), 'Chaussures');
      expect(ImagenetCategoryMap.categoryFor('trench coat'), 'Veste');
      expect(ImagenetCategoryMap.categoryFor('gown'), 'Robe');
    });

    test('"Cardigan" avec une majuscule est un chien, pas un gilet', () {
      // ImageNet contient Cardigan (Welsh Corgi) et cardigan (le vetement).
      expect(ImagenetCategoryMap.categoryFor('Cardigan'), isNull);
      expect(ImagenetCategoryMap.categoryFor('cardigan'), 'Haut');
    });

    test('une classe non vestimentaire ne donne aucune categorie', () {
      expect(ImagenetCategoryMap.categoryFor('goldfish'), isNull);
      expect(ImagenetCategoryMap.categoryFor('sports car'), isNull);
    });
  });
}
