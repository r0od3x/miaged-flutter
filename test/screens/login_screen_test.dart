import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miaged/core/constants/app_constants.dart';
import 'package:miaged/providers/session_provider.dart';
import 'package:miaged/screens/login/login_screen.dart';
import 'package:miaged/services/auth_service.dart';
import 'package:miaged/services/user_service.dart';
import 'package:provider/provider.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late SessionProvider session;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    session = SessionProvider(
      authService: AuthService(firestore: firestore),
      userService: UserService(firestore: firestore),
    );

    await firestore
        .collection(AppConstants.usersCollection)
        .doc('user1')
        .set(<String, dynamic>{'login': 'user1', 'password': 'password1'});
  });

  Future<void> pumpLogin(WidgetTester tester) {
    return tester.pumpWidget(
      ChangeNotifierProvider<SessionProvider>.value(
        value: session,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
  }

  group('US#1 - interface de login', () {
    testWidgets('critere #1 : headerBar, deux champs et un bouton',
        (WidgetTester tester) async {
      await pumpLogin(tester);

      expect(find.widgetWithText(AppBar, AppConstants.appName), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('critere #2 : les champs sont Login et Password',
        (WidgetTester tester) async {
      await pumpLogin(tester);

      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
    });

    testWidgets('critere #3 : le champ password est obfusque',
        (WidgetTester tester) async {
      await pumpLogin(tester);

      final TextField password = tester.widget<TextField>(
        find.byType(TextField).last,
      );
      expect(password.obscureText, isTrue);
    });

    testWidgets('critere #4 : le libelle du bouton est "Se connecter"',
        (WidgetTester tester) async {
      await pumpLogin(tester);

      expect(
        find.widgetWithText(ElevatedButton, 'Se connecter'),
        findsOneWidget,
      );
    });

    testWidgets('critere #5 : un utilisateur existant est connecte',
        (WidgetTester tester) async {
      await pumpLogin(tester);

      await tester.enterText(find.byType(TextFormField).first, 'user1');
      await tester.enterText(find.byType(TextFormField).last, 'password1');
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(session.isLoggedIn, isTrue);
      expect(session.userId, 'user1');
    });

    testWidgets('critere #5 : un utilisateur inconnu ne connecte pas et '
        'l application reste fonctionnelle', (WidgetTester tester) async {
      await pumpLogin(tester);

      await tester.enterText(find.byType(TextFormField).first, 'inconnu');
      await tester.enterText(find.byType(TextFormField).last, 'xxx');
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(session.isLoggedIn, isFalse);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('critere #6 : champs vides, l application reste fonctionnelle',
        (WidgetTester tester) async {
      await pumpLogin(tester);

      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(session.isLoggedIn, isFalse);
      expect(find.text('Login requis'), findsOneWidget);
      expect(find.text('Password requis'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
