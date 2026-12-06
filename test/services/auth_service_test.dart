import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miaged/core/constants/app_constants.dart';
import 'package:miaged/models/app_user.dart';
import 'package:miaged/services/auth_service.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late AuthService service;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    service = AuthService(firestore: firestore);

    await firestore
        .collection(AppConstants.usersCollection)
        .doc('user1')
        .set(<String, dynamic>{
      'login': 'user1',
      'password': 'password1',
      'city': 'Nice',
    });
  });

  group('US#1 - verification en base', () {
    test('retourne l utilisateur quand login et password sont corrects',
        () async {
      final AppUser? user = await service.signIn('user1', 'password1');

      expect(user, isNotNull);
      expect(user!.login, 'user1');
      expect(user.city, 'Nice');
    });

    test('retourne null quand l utilisateur n existe pas', () async {
      expect(await service.signIn('inconnu', 'password1'), isNull);
    });

    test('retourne null quand le password est incorrect', () async {
      expect(await service.signIn('user1', 'mauvais'), isNull);
    });

    test('retourne null quand les champs sont vides (critere #6)', () async {
      expect(await service.signIn('', ''), isNull);
    });
  });
}
