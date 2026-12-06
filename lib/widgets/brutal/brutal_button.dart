import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Bouton du design system : aplat colore, trait noir et ombre nette qui
/// s'ecrase a l'appui (le bouton se deplace sur l'ombre).
///
/// Le widget interne reste un [ElevatedButton] : le style est porte par le
/// theme, l'ombre par ce conteneur.
class BrutalButton extends StatefulWidget {
  const BrutalButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppTheme.yellow,
    this.icon,
    this.busy = false,
    this.offset = 4,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final IconData? icon;

  /// Affiche un indicateur de chargement a la place du libelle.
  final bool busy;
  final double offset;

  @override
  State<BrutalButton> createState() => _BrutalButtonState();
}

class _BrutalButtonState extends State<BrutalButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null && !widget.busy;
    final bool pressed = _down && enabled;

    final Widget child = widget.busy
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppTheme.ink,
            ),
          )
        : Text(widget.label);

    final ButtonStyle style = ElevatedButton.styleFrom(
      backgroundColor: widget.color,
      foregroundColor: AppTheme.ink,
    );

    final Widget button = widget.icon == null
        ? ElevatedButton(
            onPressed: enabled ? widget.onPressed : null,
            style: style,
            child: child,
          )
        : ElevatedButton.icon(
            onPressed: enabled ? widget.onPressed : null,
            style: style,
            icon: widget.busy
                ? const SizedBox.shrink()
                : Icon(widget.icon, size: 20),
            label: child,
          );

    return Listener(
      onPointerDown: (_) => setState(() => _down = true),
      onPointerUp: (_) => setState(() => _down = false),
      onPointerCancel: (_) => setState(() => _down = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        transform: Matrix4.translationValues(
          pressed ? widget.offset : 0,
          pressed ? widget.offset : 0,
          0,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
          boxShadow: pressed || !enabled
              ? const <BoxShadow>[]
              : AppTheme.shadow(dx: widget.offset, dy: widget.offset),
        ),
        child: button,
      ),
    );
  }
}

/// Variante secondaire : fond blanc, meme trait et meme ombre.
class BrutalGhostButton extends StatelessWidget {
  const BrutalGhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Widget button = icon == null
        ? OutlinedButton(onPressed: onPressed, child: Text(label))
        : OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 20),
            label: Text(label),
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        boxShadow: onPressed == null ? const <BoxShadow>[] : AppTheme.shadow(),
      ),
      child: button,
    );
  }
}
