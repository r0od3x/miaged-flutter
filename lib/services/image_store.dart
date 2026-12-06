import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'storage_service.dart';

/// Ou sont rangees les images de vetements ajoutees via US#6.
///
/// La valeur retournee est ce qui sera stocke dans le champ `imageUrl` du
/// vetement, et que [ClotheImage] saura afficher.
abstract class ImageStore {
  Future<String> save({required Uint8List bytes, required String fileName});
}

/// Range l'image dans Firebase Storage et retourne son URL de telechargement.
///
/// Demande l'activation de Firebase Storage sur le projet (plan Blaze).
class FirebaseImageStore implements ImageStore {
  FirebaseImageStore({StorageService? storageService})
      : _storageService = storageService ?? StorageService();

  final StorageService _storageService;

  @override
  Future<String> save({
    required Uint8List bytes,
    required String fileName,
  }) {
    return _storageService.uploadClotheImage(
      bytes: bytes,
      fileName: fileName,
    );
  }
}

/// Encode l'image directement dans le document Firestore, sous forme de
/// data URI (`data:image/jpeg;base64,...`).
///
/// Evite d'avoir a activer Firebase Storage (donc le plan Blaze et une carte
/// bancaire). En contrepartie, un document Firestore est limite a 1 Mo :
/// l'image est redimensionnee et recompressee avant encodage, ce qui ramene
/// une photo de telephone a quelques dizaines de kilo-octets.
class Base64ImageStore implements ImageStore {
  const Base64ImageStore({this.maxSize = 512, this.quality = 80});

  /// Cote le plus long de l'image stockee, en pixels.
  final int maxSize;

  /// Qualite JPEG (0-100).
  final int quality;

  /// Au dela, on refuse : le document Firestore ne passerait pas.
  static const int maxEncodedBytes = 900 * 1024;

  @override
  Future<String> save({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final img.Image? decoded = img.decodeImage(bytes);

    if (decoded == null) {
      throw const FormatException('Image illisible');
    }

    final img.Image resized = decoded.width >= decoded.height
        ? img.copyResize(decoded, width: maxSize)
        : img.copyResize(decoded, height: maxSize);

    final Uint8List jpeg = img.encodeJpg(resized, quality: quality);
    final String encoded = base64Encode(jpeg);

    if (encoded.length > maxEncodedBytes) {
      throw StateError(
        'Image trop lourde apres compression (${encoded.length} octets)',
      );
    }

    return 'data:image/jpeg;base64,$encoded';
  }
}
