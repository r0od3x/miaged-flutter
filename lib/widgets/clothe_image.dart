import 'dart:convert';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

/// Image d'un vetement, avec placeholder et gestion d'erreur.
///
/// Accepte deux formes de source :
///  - un data URI `data:image/...;base64,...` (catalogue et uploads US#6) ;
///  - une URL http(s), affichee et mise en cache par `CachedNetworkImage`.
///
/// Le fond est volontairement creme : les photos de catalogue sont des
/// detourages a fond transparent, ils se posent donc sur la couleur de page.
class ClotheImage extends StatelessWidget {
  const ClotheImage({
    super.key,
    required this.url,
    this.width = 64,
    this.height = 64,
    this.radius = AppTheme.radiusSmall,
    this.framed = true,
    this.background = AppTheme.canvas,
    this.padding = EdgeInsets.zero,
  });

  final String url;
  final double width;
  final double height;
  final double radius;

  /// Entoure l'image du trait noir du design system.
  final bool framed;
  final Color background;
  final EdgeInsetsGeometry padding;

  static const String _dataPrefix = 'data:';

  /// Decode un data URI base64, ou `null` si ce n'en est pas un.
  Uint8List? get _inlineBytes {
    if (!url.startsWith(_dataPrefix)) {
      return null;
    }

    final int separator = url.indexOf(',');
    if (separator == -1) {
      return null;
    }

    try {
      return base64Decode(url.substring(separator + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // `width` peut valoir `double.infinity` (image pleine largeur) : la
    // taille de l'icone se derive de la premiere dimension finie.
    final double reference = width.isFinite
        ? width
        : (height.isFinite ? height : 64);

    final Widget fallback = Center(
      child: Icon(
        Icons.checkroom,
        size: (reference * 0.42).clamp(18, 72),
        color: AppTheme.ink.withValues(alpha: 0.28),
      ),
    );

    final Widget child;

    if (url.isEmpty) {
      child = fallback;
    } else if (url.startsWith(_dataPrefix)) {
      final Uint8List? bytes = _inlineBytes;
      child = bytes == null
          ? fallback
          : Image.memory(
              bytes,
              fit: BoxFit.contain,
              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stack,
              ) =>
                  fallback,
            );
    } else {
      child = CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.contain,
        placeholder: (BuildContext context, String _) => fallback,
        errorWidget: (BuildContext context, String url, Object error) =>
            fallback,
      );
    }

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
        border: framed ? AppTheme.border : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
