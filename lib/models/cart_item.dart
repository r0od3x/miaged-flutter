import 'package:cloud_firestore/cloud_firestore.dart';

import 'clothe.dart';

/// Ligne du panier : `carts/{login}/items/{itemId}`.
///
/// Les informations du vetement sont dupliquees pour que le panier reste
/// affichable meme si le vetement est modifie ou supprime du catalogue.
class CartItem {
  const CartItem({
    required this.id,
    required this.clotheId,
    required this.title,
    required this.size,
    required this.price,
    required this.imageUrl,
    this.addedAt,
  });

  final String id;
  final String clotheId;
  final String title;
  final String size;
  final double price;
  final String imageUrl;
  final DateTime? addedAt;

  factory CartItem.fromClothe(Clothe clothe) {
    return CartItem(
      id: '',
      clotheId: clothe.id,
      title: clothe.title,
      size: clothe.size,
      price: clothe.price,
      imageUrl: clothe.imageUrl,
    );
  }

  factory CartItem.fromMap(String id, Map<String, dynamic> map) {
    return CartItem(
      id: id,
      clotheId: (map['clotheId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      size: (map['size'] as String?) ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      imageUrl: (map['imageUrl'] as String?) ?? '',
      addedAt: (map['addedAt'] as Timestamp?)?.toDate(),
    );
  }

  factory CartItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return CartItem.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'clotheId': clotheId,
      'title': title,
      'size': size,
      'price': price,
      'imageUrl': imageUrl,
      'addedAt': FieldValue.serverTimestamp(),
    };
  }
}
