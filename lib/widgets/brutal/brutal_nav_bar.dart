import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Barre de navigation basse (US#2 - criteres #1 et #2).
///
/// Reste un [BottomNavigationBar] : l'habillage neo-brutaliste passe par un
/// bandeau borde et par des icones actives posees dans une pastille jaune,
/// ce qui donne a l'entree courante une couleur nettement differente.
class BrutalNavBar extends StatelessWidget {
  const BrutalNavBar({
    super.key,
    required this.index,
    required this.onChanged,
    required this.items,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final List<BrutalNavItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: AppTheme.side),
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: index,
          onTap: onChanged,
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          showUnselectedLabels: true,
          selectedItemColor: AppTheme.ink,
          unselectedItemColor: AppTheme.muted,
          selectedLabelStyle: AppTheme.label.copyWith(fontSize: 11),
          unselectedLabelStyle:
              AppTheme.label.copyWith(fontSize: 11, color: AppTheme.muted),
          items: items
              .map(
                (BrutalNavItem item) => BottomNavigationBarItem(
                  label: item.label,
                  icon: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Icon(item.icon, size: 22),
                  ),
                  activeIcon: Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.yellow,
                      border: Border.all(color: AppTheme.ink, width: 2),
                      borderRadius: BorderRadius.circular(AppTheme.pill),
                    ),
                    child: Icon(item.activeIcon ?? item.icon, size: 20),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

/// Entree de la barre de navigation.
class BrutalNavItem {
  const BrutalNavItem({
    required this.label,
    required this.icon,
    this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData? activeIcon;
}
