import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/clothe.dart';
import '../../providers/session_provider.dart';
import '../../services/cart_service.dart';
import '../../widgets/brutal/brutal_box.dart';
import '../../widgets/brutal/brutal_button.dart';
import '../../widgets/clothe_image.dart';

/// US#3 : [MVP] Detail d'un vetement.
///
/// Criteres d'acceptation couverts :
///  - #1 : image, titre, categorie, taille, marque et prix
///  - #2 : bouton "Retour" vers la liste et bouton "Ajouter au panier"
///         qui ajoute le vetement au panier de l'utilisateur (en base)
///
/// L'ecran n'expose qu'une seule zone deroulante : la fiche entiere defile
/// d'un bloc, boutons compris.
class ClotheDetailScreen extends StatefulWidget {
  const ClotheDetailScreen({
    super.key,
    required this.clothe,
    this.cartService,
  });

  static const String route = '/clothe';

  final Clothe clothe;

  /// Injectable pour les tests.
  final CartService? cartService;

  @override
  State<ClotheDetailScreen> createState() => _ClotheDetailScreenState();
}

class _ClotheDetailScreenState extends State<ClotheDetailScreen> {
  late final CartService _cartService = widget.cartService ?? CartService();
  bool _adding = false;

  /// Critere #2 : ajout du vetement dans le panier de l'utilisateur.
  Future<void> _addToCart() async {
    final SessionProvider session = context.read<SessionProvider>();
    setState(() => _adding = true);

    String message = '${widget.clothe.title} ajoute au panier';
    Color background = AppTheme.ink;

    try {
      await _cartService.addClothe(session.userId, widget.clothe);
    } catch (e) {
      debugPrint('[PANIER] Erreur lors de l ajout : $e');
      message = 'Impossible d ajouter ce vetement au panier';
      background = AppTheme.danger;
    }

    if (!mounted) {
      return;
    }

    setState(() => _adding = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: background),
      );
  }

  @override
  Widget build(BuildContext context) {
    final Clothe clothe = widget.clothe;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: Text(clothe.title, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: <Widget>[
            // Critere #1 : l'image du vetement.
            BrutalBox(
              padding: const EdgeInsets.all(10),
              offset: 5,
              child: ClotheImage(
                url: clothe.imageUrl,
                width: double.infinity,
                height: 280,
                framed: false,
                radius: AppTheme.radiusSmall,
              ),
            ),
            const SizedBox(height: 24),

            // Critere #1 : le titre.
            Text(clothe.title, style: AppTheme.display.copyWith(fontSize: 26)),
            const SizedBox(height: 14),

            // Critere #1 : le prix, mis en avant.
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: AppTheme.yellow,
                  border: AppTheme.border,
                  borderRadius: BorderRadius.circular(AppTheme.pill),
                  boxShadow: AppTheme.shadow(dx: 3, dy: 3),
                ),
                child: Text(
                  Formatters.price(clothe.price),
                  style: AppTheme.price.copyWith(fontSize: 19),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Critere #1 : categorie, taille et marque.
            BrutalBox(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: Column(
                children: <Widget>[
                  _DetailRow(label: 'Categorie', value: clothe.category),
                  const Divider(height: 1),
                  _DetailRow(label: 'Taille', value: clothe.size),
                  const Divider(height: 1),
                  _DetailRow(label: 'Marque', value: clothe.brand),
                ],
              ),
            ),
          ],
        ),
      ),

      // Critere #2 : les deux boutons sont ancres en bas de l'ecran, donc
      // toujours atteignables sans avoir a derouler la fiche.
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border(top: AppTheme.side),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Row(
              children: <Widget>[
                // Critere #2 : bouton "Retour" vers la liste des vetements.
                Expanded(
                  child: BrutalGhostButton(
                    label: 'Retour',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 12),

                // Critere #2 : bouton "Ajouter au panier".
                Expanded(
                  flex: 2,
                  child: BrutalButton(
                    label: 'Ajouter au panier',
                    icon: Icons.add_shopping_cart,
                    color: AppTheme.pink,
                    busy: _adding,
                    onPressed: _addToCart,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ligne "libelle / valeur" de la fiche produit.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(width: 110, child: Text(label, style: AppTheme.label)),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: AppTheme.bodyStrong,
            ),
          ),
        ],
      ),
    );
  }
}
