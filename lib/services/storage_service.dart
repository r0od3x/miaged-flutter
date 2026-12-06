import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import '../core/constants/app_constants.dart';

/// Upload des images de vetements sur Firebase Storage (US#6).
class StorageService {
  StorageService({FirebaseStorage? storage}) : _injected = storage;

  final FirebaseStorage? _injected;

  /// Resolu a la premiere utilisation : une sous-classe de test qui
  /// redefinit [uploadClotheImage] n'a ainsi jamais besoin de Firebase.
  late final FirebaseStorage _storage = _injected ?? FirebaseStorage.instance;

  /// Envoie l'image et retourne son URL publique de telechargement.
  Future<String> uploadClotheImage({
    required Uint8List bytes,
    required String fileName,
    String contentType = 'image/jpeg',
  }) async {
    final String safeName =
        '${DateTime.now().millisecondsSinceEpoch}_$fileName';

    final Reference ref =
        _storage.ref('${AppConstants.clothesStoragePath}/$safeName');

    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }
}
