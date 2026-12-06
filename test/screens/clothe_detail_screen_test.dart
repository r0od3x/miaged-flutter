import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miaged/core/constants/app_constants.dart';
import 'package:miaged/models/cart_item.dart';
import 'package:miaged/models/clothe.dart';
import 'package:miaged/providers/session_provider.dart';
import 'package:miaged/screens/detail/clothe_detail_screen.dart';
import 'package:miaged/services/auth_service.dart';
import 'package:miaged/services/cart_service.dart';
import 'package:miaged/services/user_service.dart';
import 'package:provider/provider.dart';

const Clothe _clothe = Clothe(
  id: 'c1',
  title: 'Jean slim',
  category: 'Pantalon',
  size: 'M',
  brand: 'Levis',
  price: 49.9,
  imageUrl: '',
);

void main() {
  late FakeFirebaseFirestore firestore;
  late SessionProvider session;
  late CartService cartService;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    cartService = CartService(firestore: firestore);
    session = SessionProvider(
      authService: AuthService(firestore: firestore),
      userService: UserService(firestore: firestore),
    );

    await firestore
        .collection(AppConstants.usersCollection)
        .doc('user1')
        .set(<String, dynamic>{'login': 'user1', 'password': 'password1'});
    await session.signIn('user1', 'password1');
  });

  Future<void> pumpDetail(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<SessionProvider>.value(
        value: session,
        child: MaterialApp(
          home: ClotheDetailScreen(clothe: _clothe, cartService: cartService),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// La fiche produit est scrollable : le bouton "Retour" est en bas.
  Future<void> scrollToRetour(WidgetTester tester) {
    return tester.scrollUntilVisible(find.text('Retour'), 200);
  }

  group('US#3 - detail d un vetement', () {
    testWidgets('critere #1 : titre, categorie, taille, marque et prix',
        (WidgetTester tester) async {
      await pumpDetail(tester);

      expect(find.text('Jean slim'), findsNWidgets(2)); // AppBar + corps
      expect(find.text('Pantalon'), findsOneWidget);
      expect(find.text('M'), findsOneWidget);
      expect(find.text('Levis'), findsOneWidget);
      expect(find.textContaining('49,90'), findsOneWidget);
    });

    testWidgets('critere #2 : les boutons Retour et Ajouter au panier',
        (WidgetTester tester) async {
      await pumpDetail(tester);

      expect(find.text('Ajouter au panier'), findsOneWidget);

      await scrollToRetour(tester);
      expect(find.text('Retour'), findsOneWidget);
    });

    testWidgets('critere #2 : "Ajouter au panier" ecrit en base',
        (WidgetTester tester) async {
      await pumpDetail(tester);

      await tester.tap(find.text('Ajouter au panier'));
      await tester.pumpAndSettle();

      final List<CartItem> items =
          await cartService.watchItems('user1').first;

      expect(items, hasLength(1));
      expect(items.single.clotheId, 'c1');
      expect(items.single.price, 49.9);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('critere #2 : "Retour" revient a l ecran precedent',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<SessionProvider>.value(
          value: session,
          child: MaterialApp(
            home: Builder(
              builder: (BuildContext context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ClotheDetailScreen(
                        clothe: _clothe,
                        cartService: cartService,
                      ),
                    ),
                  ),
                  child: const Text('ouvrir'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();

      await scrollToRetour(tester);
      expect(find.text('Retour'), findsOneWidget);

      await tester.tap(find.text('Retour'));
      await tester.pumpAndSettle();

      expect(find.text('ouvrir'), findsOneWidget);
      expect(find.text('Retour'), findsNothing);
    });
  });
}
