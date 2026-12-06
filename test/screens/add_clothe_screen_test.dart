import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miaged/models/clothe.dart';
import 'package:miaged/screens/add_clothe/add_clothe_screen.dart';
import 'package:miaged/services/category_classifier.dart';
import 'package:miaged/services/clothes_service.dart';
import 'package:miaged/services/image_store.dart';

/// Classifieur de test : retourne toujours la meme categorie.
class _FakeClassifier implements CategoryClassifier {
  _FakeClassifier(this.category);

  final String? category;
  int calls = 0;

  @override
  Future<String?> classify(Uint8List imageBytes) async {
    calls++;
    return category;
  }
}

/// Stockage d'image de test : ne touche ni a Firebase ni a l'encodage.
class _FakeImageStore implements ImageStore {
  @override
  Future<String> save({
    required Uint8List bytes,
    required String fileName,
  }) async {
    return 'https://example.test/$fileName';
  }
}

/// PNG 1x1 valide : `Image.memory` doit pouvoir le decoder.
final Uint8List _onePixelPng = Uint8List.fromList(<int>[137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, 0, 0, 0, 10, 73, 68, 65, 84, 120, 156, 99, 0, 1, 0, 0, 5, 0, 1, 13, 10, 45, 180, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]);

void main() {
  late FakeFirebaseFirestore firestore;
  late ClothesService clothesService;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    clothesService = ClothesService(firestore: firestore);
  });

  Future<XFile?> pickFakeImage() async {
    return XFile.fromData(
      _onePixelPng,
      // `name` est derive de `path` sur desktop/mobile.
      path: 'jean.jpg',
      name: 'jean.jpg',
      mimeType: 'image/png',
    );
  }

  Future<void> pumpAdd(
    WidgetTester tester, {
    required CategoryClassifier classifier,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AddClotheScreen(
          clothesService: clothesService,
          imageStore: _FakeImageStore(),
          classifier: classifier,
          pickImageFn: pickFakeImage,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Remplit les champs texte et la taille.
  Future<void> fillForm(WidgetTester tester) async {
    await tester.enterText(find.widgetWithText(TextFormField, 'Titre'),
        'Jean slim');
    await tester.enterText(find.widgetWithText(TextFormField, 'Marque'),
        'Levis');
    await tester.enterText(find.widgetWithText(TextFormField, 'Prix'), '49');

    final Finder taille =
        find.widgetWithText(DropdownButtonFormField<String>, 'Taille');
    // Le dropdown est en limite de viewport : il faut l'amener a l'ecran.
    await tester.ensureVisible(taille);
    await tester.pumpAndSettle();
    await tester.tap(taille);
    await tester.pumpAndSettle();
    await tester.tap(find.text('M').last);
    await tester.pumpAndSettle();
  }

  /// Le bouton "Valider" est en bas du formulaire scrollable : la ListView
  /// ne construit pas les enfants hors viewport.
  /// `scrollable` est explicite : le DropdownButtonFormField ajoute un
  /// second Scrollable a l'arbre.
  Future<void> scrollToValider(WidgetTester tester) {
    return tester.scrollUntilVisible(
      find.text('Valider'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }

  group('US#6 - ajouter un nouveau vetement', () {
    testWidgets('critere #2 : le formulaire contient tous les champs',
        (WidgetTester tester) async {
      await pumpAdd(tester, classifier: _FakeClassifier('Pantalon'));

      expect(find.text('Ajouter une image'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Titre'), findsOneWidget);
      expect(find.textContaining('Categorie'), findsWidgets);
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Marque'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Prix'), findsOneWidget);

      await scrollToValider(tester);
      expect(find.text('Valider'), findsOneWidget);
    });

    testWidgets('critere #2 : la categorie est deduite de l image uploadee',
        (WidgetTester tester) async {
      final _FakeClassifier classifier = _FakeClassifier('Pantalon');
      await pumpAdd(tester, classifier: classifier);

      expect(find.text('Ajoutez une image'), findsOneWidget);

      await tester.tap(find.text('Ajouter une image'));
      await tester.pumpAndSettle();

      expect(classifier.calls, 1);
      expect(find.text('Pantalon'), findsOneWidget);
      expect(find.text('Ajoutez une image'), findsNothing);
    });

    testWidgets('critere #2 : la categorie n est pas saisissable',
        (WidgetTester tester) async {
      await pumpAdd(tester, classifier: _FakeClassifier('Pantalon'));

      await tester.tap(find.text('Ajouter une image'));
      await tester.pumpAndSettle();

      // Aucun champ de saisie ne porte la categorie : elle est affichee
      // dans un InputDecorator en lecture seule.
      expect(
        find.widgetWithText(TextFormField, 'Pantalon'),
        findsNothing,
      );
      expect(find.text('Pantalon'), findsOneWidget);
    });

    testWidgets('critere #2 : le prix n accepte que les chiffres',
        (WidgetTester tester) async {
      await pumpAdd(tester, classifier: _FakeClassifier('Pantalon'));

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Prix'),
        'ab49cd',
      );
      await tester.pump();

      expect(find.text('49'), findsOneWidget);
    });

    testWidgets('critere #3 : "Valider" enregistre le vetement en base',
        (WidgetTester tester) async {
      await pumpAdd(tester, classifier: _FakeClassifier('Pantalon'));

      await tester.tap(find.text('Ajouter une image'));
      await tester.pumpAndSettle();
      await fillForm(tester);

      await scrollToValider(tester);
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();

      final List<Clothe> clothes = await clothesService.watchAll().first;

      expect(clothes, hasLength(1));
      final Clothe saved = clothes.single;
      expect(saved.title, 'Jean slim');
      expect(saved.category, 'Pantalon'); // deduite par l IA
      expect(saved.size, 'M');
      expect(saved.brand, 'Levis');
      expect(saved.price, 49);
      expect(saved.imageUrl, 'https://example.test/jean.jpg');
    });

    testWidgets('sans image, rien n est enregistre',
        (WidgetTester tester) async {
      await pumpAdd(tester, classifier: _FakeClassifier('Pantalon'));

      await scrollToValider(tester);
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();

      expect(await clothesService.watchAll().first, isEmpty);
      expect(find.text('Choisissez une image'), findsOneWidget);
    });

    testWidgets('quand l IA ne detecte rien, le champ le signale',
        (WidgetTester tester) async {
      await pumpAdd(tester, classifier: _FakeClassifier(null));

      await tester.tap(find.text('Ajouter une image'));
      await tester.pumpAndSettle();

      expect(find.text('Categorie non detectee'), findsOneWidget);
    });
  });
}
