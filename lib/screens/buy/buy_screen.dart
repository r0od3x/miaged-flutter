import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../models/clothe.dart';
import '../../services/clothes_service.dart';
import '../../widgets/clothe_tile.dart';
import '../../widgets/empty_state.dart';
import '../detail/clothe_detail_screen.dart';

/// US#2 : [MVP] Liste des vetements (onglet "Acheter").
///
/// Criteres d'acceptation couverts :
///  - #3 : liste deroulante de tous les vetements
///  - #4 : image, titre, taille et prix pour chaque vetement
///  - #5 : le clic sur une entree affiche le detail (US#3)
///  - #6 : la liste est recuperee depuis Firestore
///
/// Les criteres #1 et #2 (BottomNavigationBar) sont geres par `HomeScreen`.
class BuyScreen extends StatefulWidget {
  const BuyScreen({super.key, this.clothesService});

  /// Injectable pour les tests ; en production le service par defaut suffit.
  final ClothesService? clothesService;

  @override
  State<BuyScreen> createState() => _BuyScreenState();
}

class _BuyScreenState extends State<BuyScreen> {
  late final ClothesService _service =
      widget.clothesService ?? ClothesService();

  /// `null` signifie "toutes les categories".
  String? _category;

  void _openDetail(Clothe clothe) {
    // Critere #5 : navigation vers la page de detail.
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ClotheDetailScreen(clothe: clothe),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Critere #6 : les vetements viennent de la base de donnees.
    return StreamBuilder<List<Clothe>>(
      stream: _service.watchAll(),
      builder: (BuildContext context, AsyncSnapshot<List<Clothe>> snapshot) {
        if (snapshot.hasError) {
          return const EmptyState(
            icon: Icons.cloud_off,
            message: 'Impossible de charger les vetements',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final List<Clothe> all = snapshot.data ?? <Clothe>[];

        if (all.isEmpty) {
          return const EmptyState(
            icon: Icons.checkroom,
            message: 'Aucun vetement disponible pour le moment',
          );
        }

        // Seules les categories reellement presentes sont proposees.
        final List<String> available = AppConstants.categories
            .where((String c) => all.any((Clothe v) => v.category == c))
            .toList();

        final List<Clothe> clothes = _category == null
            ? all
            : all.where((Clothe c) => c.category == _category).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _CategoryFilter(
              categories: available,
              selected: _category,
              onChanged: (String? value) =>
                  setState(() => _category = value),
            ),

            // Critere #3 : liste deroulante.
            Expanded(
              child: clothes.isEmpty
                  ? const EmptyState(
                      icon: Icons.filter_alt_off_outlined,
                      message: 'Aucun vetement dans cette categorie',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 4, bottom: 20),
                      itemCount: clothes.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Clothe clothe = clothes[index];
                        // Critere #4 : image, titre, taille, prix.
                        return ClotheTile(
                          clothe: clothe,
                          onTap: () => _openDetail(clothe),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// Barre de filtres par categorie.
///
/// Volontairement un `SingleChildScrollView` et non une `ListView`
/// horizontale : l'ecran ne doit exposer qu'une seule liste deroulante.
class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({
    required this.categories,
    required this.selected,
    required this.onChanged,
  });

  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: <Widget>[
            _FilterChip(
              label: 'Tout',
              active: selected == null,
              onTap: () => onChanged(null),
            ),
            for (final String category in categories) ...<Widget>[
              const SizedBox(width: 8),
              _FilterChip(
                label: category,
                active: selected == category,
                onTap: () => onChanged(category),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppTheme.ink : AppTheme.surface,
          border: AppTheme.border,
          borderRadius: BorderRadius.circular(AppTheme.pill),
          boxShadow: active ? const <BoxShadow>[] : AppTheme.shadow(dx: 2, dy: 2),
        ),
        child: Text(
          label,
          style: AppTheme.label.copyWith(
            color: active ? AppTheme.canvas : AppTheme.ink,
          ),
        ),
      ),
    );
  }
}
