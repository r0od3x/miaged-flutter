import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miaged/core/constants/app_constants.dart';
import 'package:miaged/models/clothe.dart';
import 'package:miaged/providers/session_provider.dart';
import 'package:miaged/screens/cart/cart_screen.dart';
import 'package:miaged/services/auth_service.dart';
import 'package:miaged/services/cart_service.dart';
import 'package:miaged/services/user_service.dart';
import 'package:provider/provider.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late SessionProvider session;
  late CartService cartService;

  const Clothe jean = Clothe(
    id: 'c1',
    title: 'Jean slim',
    category: 'Pantalon',
    size: 'M',
    brand: 'Levis',
    price: 49.9,
    imageUrl: '',
  );
  const Clothe tee = Clothe(
    id: 'c2',
    title: 'Tee-shirt blanc',
    category: 'Haut',
    size: 'L',
    brand: 'Uniqlo',
    price: 19.5,
    imageUrl: '',
  );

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

    await cartService.addClothe('user1', jean);
    await cartService.addClothe('user1', tee);
  });

  Future<void> pumpCart(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<SessionProvider>.value(
        value: session,
        child: MaterialApp(
          home: Scaffold(body: CartScreen(cartService: cartService)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('US#4 - le panier', () {
    testWidgets('critere #1 : titre, taille et prix de chaque vetement',
        (WidgetTester tester) async {
      await pumpCart(tester);

      expect(find.text('Jean slim'), findsOneWidget);
      expect(find.text('Tee-shirt blanc'), findsOneWidget);
      expect(find.textContaining('Taille M'), findsOneWidget);
      expect(find.textContaining('49,90'), findsOneWidget);
    });

    testWidgets('critere #2 : le total general est la somme des prix',
        (WidgetTester tester) async {
      await pumpCart(tester);

      expect(find.text('Total'), findsOneWidget);
      // 49,90 + 19,50 = 69,40
      expect(find.textContaining('69,40'), findsOneWidget);
    });

    testWidgets('critere #3 : la croix retire le produit et met a jour '
        'le total', (WidgetTester tester) async {
      await pumpCart(tester);

      expect(find.byIcon(Icons.close), findsNWidgets(2));

      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pumpAndSettle();

      expect(find.text('Jean slim'), findsNothing);
      expect(find.byIcon(Icons.close), findsOneWidget);
      // Il ne reste que le tee-shirt : 19,50
      expect(find.textContaining('19,50'), findsWidgets);
      expect(find.textContaining('69,40'), findsNothing);
    });

    testWidgets('critere #4 : aucun bouton d action en dehors des croix',
        (WidgetTester tester) async {
      await pumpCart(tester);

      expect(find.byType(ElevatedButton), findsNothing);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.byType(TextButton), findsNothing);
      expect(find.textContaining('Payer'), findsNothing);
    });

    testWidgets('affiche un message quand le panier est vide',
        (WidgetTester tester) async {
      await cartService.removeItem(
        'user1',
        (await cartService.watchItems('user1').first).first.id,
      );
      await cartService.removeItem(
        'user1',
        (await cartService.watchItems('user1').first).first.id,
      );

      await pumpCart(tester);

      expect(find.textContaining('panier est vide'), findsOneWidget);
    });
  });
}
