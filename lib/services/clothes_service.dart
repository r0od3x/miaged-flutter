import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/clothe.dart';

/// US#2 / US#3 / US#6 : acces au catalogue de vetements.
class ClothesService {
  ClothesService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _clothes =>
      _db.collection(AppConstants.clothesCollection);

  /// Liste temps reel de tous les vetements (US#2 - critere #6).
  Stream<List<Clothe>> watchAll() {
    return _clothes.orderBy('title').snapshots().map(
          (QuerySnapshot<Map<String, dynamic>> snap) =>
              snap.docs.map(Clothe.fromDoc).toList(),
        );
  }

  Future<Clothe?> getById(String id) async {
    final DocumentSnapshot<Map<String, dynamic>> doc =
        await _clothes.doc(id).get();
    return doc.exists ? Clothe.fromDoc(doc) : null;
  }

  /// US#6 : ajout d'un nouveau vetement en base.
  Future<String> add(Clothe clothe) async {
    final DocumentReference<Map<String, dynamic>> ref =
        await _clothes.add(clothe.toMap());
    return ref.id;
  }
}
