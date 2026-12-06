import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

/// Champ de saisie reutilise dans le login, le profil et l'ajout de vetement.
///
/// Le libelle reste porte par la decoration du champ (et non par un texte
/// separe) : c'est ce qui le rattache au champ pour l'accessibilite.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.obscure = false,
    this.readOnly = false,
    this.digitsOnly = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.suffixIcon,
    this.onSubmitted,
    this.validator,
  });

  final String label;
  final TextEditingController controller;

  /// US#1 - critere #3 / US#5 : password obfusque.
  final bool obscure;

  /// US#5 - critere #2 : login en lecture seule.
  final bool readOnly;

  /// US#5 / US#6 : clavier numerique et chiffres uniquement.
  final bool digitsOnly;

  final bool enabled;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        readOnly: readOnly,
        enabled: enabled,
        validator: validator,
        textInputAction: textInputAction,
        onFieldSubmitted: onSubmitted,
        cursorColor: AppTheme.ink,
        cursorWidth: 2.5,
        style: AppTheme.bodyStrong,
        keyboardType:
            keyboardType ?? (digitsOnly ? TextInputType.number : null),
        inputFormatters: digitsOnly
            ? <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly]
            : null,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: suffixIcon,
          // Un champ en lecture seule est grise pour se distinguer.
          fillColor: readOnly ? const Color(0xFFEDE7E1) : AppTheme.surface,
        ),
      ),
    );
  }
}
