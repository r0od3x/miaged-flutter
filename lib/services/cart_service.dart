import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/cart_item.dart';
import '../models/clothe.dart';

/// US#3 / US#4 : gestion du panier de l'utilisateur connecte.
///
/// Structure : `carts/{login}/items/{itemId}`.
class CartService {
  CartService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _items(String userId) {
    return _db
        .collection(AppConstants.cartsCollection)
        .doc(userId)
        .collection(AppConstants.cartItemsSubCollection);
  }

  /// Contenu du panier en temps reel (US#4 - critere #1).
  Stream<List<CartItem>> watchItems(String userId) {
    return _items(userId).snapshots().map(
          (QuerySnapshot<Map<String, dynamic>> snap) =>
              snap.docs.map(CartItem.fromDoc).toList(),
        );
  }

  /// US#3 - critere #2 : bouton "Ajouter au panier".
  Future<void> addClothe(String userId, Clothe clothe) {
    return _items(userId).add(CartItem.fromClothe(clothe).toMap());
  }

  /// US#4 - critere #3 : la croix retire le produit du panier.
  Future<void> removeItem(String userId, String itemId) {
    return _items(userId).doc(itemId).delete();
  }

  /// US#4 - critere #2 : total general du panier.
  static double total(List<CartItem> items) {
    return items.fold<double>(0, (double sum, CartItem i) => sum + i.price);
  }
}
