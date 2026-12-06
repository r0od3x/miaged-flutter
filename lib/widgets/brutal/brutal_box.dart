import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Surface de base du design system : aplat, trait noir epais et ombre
/// portee nette. Toutes les cartes et encarts de l'application en derivent.
class BrutalBox extends StatelessWidget {
  const BrutalBox({
    super.key,
    required this.child,
    this.color = AppTheme.surface,
    this.padding = const EdgeInsets.all(16),
    this.radius = AppTheme.radius,
    this.elevated = true,
    this.offset = 4,
    this.onTap,
    this.clip = false,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// `false` retire l'ombre portee (utile a l'interieur d'une autre carte).
  final bool elevated;
  final double offset;
  final VoidCallback? onTap;

  /// Rogne le contenu au rayon de la carte (images en bord a bord).
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final BorderRadius corners = BorderRadius.circular(radius);

    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: AppTheme.border,
        borderRadius: corners,
      ),
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      child: child,
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: corners,
        child: InkWell(
          onTap: onTap,
          borderRadius: corners,
          child: content,
        ),
      );
    }

    if (!elevated) {
      return content;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: AppTheme.shadow(dx: offset, dy: offset),
      ),
      child: content,
    );
  }
}

/// Petite etiquette pleine (categorie, taille, badge).
class BrutalTag extends StatelessWidget {
  const BrutalTag({
    super.key,
    required this.label,
    this.color = AppTheme.yellow,
    this.compact = false,
  });

  final String label;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: AppTheme.ink, width: 2),
        borderRadius: BorderRadius.circular(AppTheme.pill),
      ),
      child: Text(
        label,
        style: AppTheme.label.copyWith(fontSize: compact ? 10 : 11),
      ),
    );
  }
}
