import 'package:cloud_firestore/cloud_firestore.dart';

/// Utilisateur de l'application (collection `users`).
///
/// L'identifiant du document Firestore est le login de l'utilisateur.
class AppUser {
  const AppUser({
    required this.id,
    required this.login,
    required this.password,
    this.birthday = '',
    this.address = '',
    this.postalCode = '',
    this.city = '',
  });

  /// Id du document Firestore.
  final String id;
  final String login;
  final String password;

  /// Anniversaire au format "dd/MM/yyyy" (cf. modele fourni dans le sujet).
  final String birthday;
  final String address;
  final String postalCode;
  final String city;

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      login: (map['login'] as String?) ?? id,
      password: (map['password'] as String?) ?? '',
      birthday: (map['birthday'] as String?) ?? '',
      address: (map['address'] as String?) ?? '',
      postalCode: (map['postalCode'] as String?) ?? '',
      city: (map['city'] as String?) ?? '',
    );
  }

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return AppUser.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'login': login,
      'password': password,
      'birthday': birthday,
      'address': address,
      'postalCode': postalCode,
      'city': city,
    };
  }

  AppUser copyWith({
    String? login,
    String? password,
    String? birthday,
    String? address,
    String? postalCode,
    String? city,
  }) {
    return AppUser(
      id: id,
      login: login ?? this.login,
      password: password ?? this.password,
      birthday: birthday ?? this.birthday,
      address: address ?? this.address,
      postalCode: postalCode ?? this.postalCode,
      city: city ?? this.city,
    );
  }
}
