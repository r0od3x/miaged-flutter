import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user.dart';

/// US#1 : verification du couple login / password directement en base.
///
/// Le sujet ne demande pas Firebase Auth : la verification se fait dans la
/// collection `users` de Firestore.
class AuthService {
  AuthService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(AppConstants.usersCollection);

  /// Retourne l'utilisateur si le couple login/password existe, sinon `null`.
  Future<AppUser?> signIn(String login, String password) async {
    if (login.isEmpty || password.isEmpty) {
      // US#1 - critere #6 : champs vides, l'application reste fonctionnelle.
      return null;
    }

    final DocumentSnapshot<Map<String, dynamic>> doc =
        await _users.doc(login).get();

    if (!doc.exists) {
      return null;
    }

    final AppUser user = AppUser.fromDoc(doc);
    return user.password == password ? user : null;
  }
}
