import 'package:cloud_firestore/cloud_firestore.dart';

/// Vetement propose a la vente (collection `clothes`).
class Clothe {
  const Clothe({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    required this.brand,
    required this.price,
    required this.imageUrl,
  });

  final String id;
  final String title;

  /// Pantalon, Short, Haut, ... (US#6 : deduite de l'image par l'IA).
  final String category;
  final String size;
  final String brand;
  final double price;
  final String imageUrl;

  factory Clothe.fromMap(String id, Map<String, dynamic> map) {
    return Clothe(
      id: id,
      title: (map['title'] as String?) ?? '',
      category: (map['category'] as String?) ?? '',
      size: (map['size'] as String?) ?? '',
      brand: (map['brand'] as String?) ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      imageUrl: (map['imageUrl'] as String?) ?? '',
    );
  }

  factory Clothe.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Clothe.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'title': title,
      'category': category,
      'size': size,
      'brand': brand,
      'price': price,
      'imageUrl': imageUrl,
    };
  }
}
