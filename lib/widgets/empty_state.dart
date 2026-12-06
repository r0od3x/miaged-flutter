import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'brutal/brutal_box.dart';

/// Message affiche quand une liste est vide ou en erreur.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: BrutalBox(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppTheme.yellow,
                  border: AppTheme.border,
                  borderRadius: BorderRadius.circular(AppTheme.pill),
                ),
                child: Icon(icon, size: 30, color: AppTheme.ink),
              ),
              const SizedBox(height: 18),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTheme.bodyStrong,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
