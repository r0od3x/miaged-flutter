import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miaged/core/constants/app_constants.dart';
import 'package:miaged/screens/buy/buy_screen.dart';
import 'package:miaged/services/clothes_service.dart';
import 'package:miaged/widgets/clothe_tile.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late ClothesService service;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    service = ClothesService(firestore: firestore);

    await firestore
        .collection(AppConstants.clothesCollection)
        .add(<String, dynamic>{
      'title': 'Jean slim',
      'category': 'Pantalon',
      'size': 'M',
      'brand': 'Levis',
      'price': 49.9,
      'imageUrl': '',
    });
    await firestore
        .collection(AppConstants.clothesCollection)
        .add(<String, dynamic>{
      'title': 'Tee-shirt blanc',
      'category': 'Haut',
      'size': 'L',
      'brand': 'Uniqlo',
      'price': 19.5,
      'imageUrl': '',
    });
  });

  Future<void> pumpBuy(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: BuyScreen(clothesService: service))),
    );
    await tester.pumpAndSettle();
  }

  group('US#2 - liste des vetements', () {
    testWidgets('criteres #3 et #6 : la liste vient de la base',
        (WidgetTester tester) async {
      await pumpBuy(tester);

      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(ClotheTile), findsNWidgets(2));
    });

    testWidgets('critere #4 : titre, taille et prix sont affiches',
        (WidgetTester tester) async {
      await pumpBuy(tester);

      expect(find.text('Jean slim'), findsOneWidget);
      expect(find.text('Taille M'), findsOneWidget);
      expect(find.textContaining('49,90'), findsOneWidget);
    });

    testWidgets('critere #5 : le clic ouvre le detail',
        (WidgetTester tester) async {
      await pumpBuy(tester);

      await tester.tap(find.text('Jean slim'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Jean slim'), findsOneWidget);
    });

    testWidgets('affiche un message quand le catalogue est vide',
        (WidgetTester tester) async {
      final FakeFirebaseFirestore empty = FakeFirebaseFirestore();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BuyScreen(clothesService: ClothesService(firestore: empty)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Aucun vetement'), findsOneWidget);
    });
  });
}
