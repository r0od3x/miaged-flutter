import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user.dart';

/// US#5 : lecture et mise a jour du profil utilisateur.
class UserService {
  UserService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(AppConstants.usersCollection);

  Future<AppUser?> getById(String id) async {
    final DocumentSnapshot<Map<String, dynamic>> doc =
        await _users.doc(id).get();
    return doc.exists ? AppUser.fromDoc(doc) : null;
  }

  Stream<AppUser?> watchById(String id) {
    return _users.doc(id).snapshots().map(
          (DocumentSnapshot<Map<String, dynamic>> doc) =>
              doc.exists ? AppUser.fromDoc(doc) : null,
        );
  }

  /// Sauvegarde le profil (bouton "Valider" de US#5).
  Future<void> update(AppUser user) {
    return _users.doc(user.id).set(user.toMap(), SetOptions(merge: true));
  }
}
