import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miaged/core/constants/app_constants.dart';
import 'package:miaged/models/app_user.dart';
import 'package:miaged/providers/session_provider.dart';
import 'package:miaged/screens/profile/profile_screen.dart';
import 'package:miaged/services/auth_service.dart';
import 'package:miaged/services/user_service.dart';
import 'package:provider/provider.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late SessionProvider session;
  late UserService userService;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    userService = UserService(firestore: firestore);
    session = SessionProvider(
      authService: AuthService(firestore: firestore),
      userService: userService,
    );

    await firestore
        .collection(AppConstants.usersCollection)
        .doc('user1')
        .set(<String, dynamic>{
      'login': 'user1',
      'password': 'password1',
      'birthday': '12/12/1993',
      'address': 'Promenade des anglais',
      'postalCode': '06000',
      'city': 'Nice',
    });
    await session.signIn('user1', 'password1');
  });

  Future<void> pumpProfile(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<SessionProvider>.value(
        value: session,
        child: MaterialApp(
          home: Scaffold(body: ProfileScreen(userService: userService)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Amene un element a l'ecran : le formulaire de profil est long et la
  /// `ListView` ne construit pas ses enfants hors viewport.
  /// `scrollable` est explicite : chaque `TextField` ajoute lui aussi un
  /// `Scrollable` a l'arbre.
  Future<void> scrollTo(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // `scrollUntilVisible` repositionne la liste mais ne declenche pas de
    // frame : sans ce pump, la cible reste hors du viewport au moment du tap.
    await tester.pumpAndSettle();
  }

  /// Retourne le TextField portant ce libelle.
  TextField fieldWithLabel(WidgetTester tester, String label) {
    return tester.widget<TextField>(
      find.ancestor(of: find.text(label), matching: find.byType(TextField)),
    );
  }

  group('US#5 - profil utilisateur', () {
    testWidgets('critere #1 : les informations viennent de la base',
        (WidgetTester tester) async {
      await pumpProfile(tester);

      expect(find.text('user1'), findsOneWidget);
      expect(find.text('12/12/1993'), findsOneWidget);
      expect(find.text('Promenade des anglais'), findsOneWidget);
      expect(find.text('06000'), findsOneWidget);
      expect(find.text('Nice'), findsOneWidget);
    });

    testWidgets('critere #2 : le login est en lecture seule',
        (WidgetTester tester) async {
      await pumpProfile(tester);

      expect(fieldWithLabel(tester, 'Login').readOnly, isTrue);
    });

    testWidgets('critere #2 : le password est obfusque',
        (WidgetTester tester) async {
      await pumpProfile(tester);

      expect(fieldWithLabel(tester, 'Password').obscureText, isTrue);
    });

    testWidgets('critere #2 : le code postal est numerique et n accepte '
        'que les chiffres', (WidgetTester tester) async {
      await pumpProfile(tester);

      final TextField postal = fieldWithLabel(tester, 'Code Postal');
      expect(postal.keyboardType, TextInputType.number);
      expect(
        postal.inputFormatters,
        contains(isA<FilteringTextInputFormatter>()),
      );

      await tester.enterText(find.text('06000'), 'ab75010cd');
      await tester.pump();

      expect(find.text('75010'), findsOneWidget);
    });

    testWidgets('critere #3 : "Valider" sauvegarde les donnees en base',
        (WidgetTester tester) async {
      await pumpProfile(tester);

      await tester.enterText(find.text('Nice'), 'Casablanca');
      await scrollTo(tester, 'Valider');
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();

      final AppUser? saved = await userService.getById('user1');
      expect(saved!.city, 'Casablanca');
      expect(session.user!.city, 'Casablanca');
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('critere #4 : "Se deconnecter" termine la session',
        (WidgetTester tester) async {
      await pumpProfile(tester);

      expect(session.isLoggedIn, isTrue);

      // Le bouton est tout en bas du formulaire scrollable.
      await scrollTo(tester, 'Se deconnecter');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Se deconnecter'));
      await tester.pumpAndSettle();

      expect(session.isLoggedIn, isFalse);
    });

    testWidgets('US#6 : le bouton d ajout d un vetement est present',
        (WidgetTester tester) async {
      await pumpProfile(tester);

      await scrollTo(tester, 'Ajouter un vetement');
      expect(find.text('Ajouter un vetement'), findsOneWidget);
    });
  });
}
