import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:miaged/services/image_store.dart';

/// Fabrique une image JPEG de la taille demandee.
Uint8List makeJpeg(int width, int height) {
  final img.Image image = img.Image(width: width, height: height);

  // Du bruit, pour que la compression JPEG ne soit pas triviale.
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      image.setPixelRgb(x, y, (x * 7) % 256, (y * 13) % 256, (x + y) % 256);
    }
  }

  return img.encodeJpg(image, quality: 95);
}

void main() {
  group('US#6 - Base64ImageStore', () {
    const Base64ImageStore store = Base64ImageStore();

    test('produit un data URI JPEG decodable', () async {
      final String result = await store.save(
        bytes: makeJpeg(800, 600),
        fileName: 'jean.jpg',
      );

      expect(result, startsWith('data:image/jpeg;base64,'));

      final String payload = result.substring(result.indexOf(',') + 1);
      final img.Image? decoded = img.decodeImage(base64Decode(payload));

      expect(decoded, isNotNull);
    });

    test('redimensionne le cote le plus long a 512 px', () async {
      final String result = await store.save(
        bytes: makeJpeg(1600, 900),
        fileName: 'large.jpg',
      );

      final String payload = result.substring(result.indexOf(',') + 1);
      final img.Image decoded = img.decodeImage(base64Decode(payload))!;

      expect(decoded.width, 512);
      expect(decoded.height, lessThan(512));
    });

    test('une photo de telephone tient largement dans un document Firestore',
        () async {
      final String result = await store.save(
        bytes: makeJpeg(3000, 4000),
        fileName: 'photo.jpg',
      );

      // La limite dure d'un document Firestore est de 1 Mo.
      expect(result.length, lessThan(Base64ImageStore.maxEncodedBytes));
    });

    test('une image illisible remonte une erreur', () async {
      expect(
        () => store.save(
          bytes: Uint8List.fromList(<int>[0, 1, 2, 3]),
          fileName: 'broken.jpg',
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
