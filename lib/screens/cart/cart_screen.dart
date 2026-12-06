import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/cart_item.dart';
import '../../providers/session_provider.dart';
import '../../services/cart_service.dart';
import '../../widgets/brutal/brutal_box.dart';
import '../../widgets/clothe_image.dart';
import '../../widgets/empty_state.dart';

/// US#4 : [MVP] Le panier (onglet "Panier").
///
/// Criteres d'acceptation couverts :
///  - #1 : liste des vetements du panier (image, titre, taille, prix)
///  - #2 : un total general est affiche
///  - #3 : une croix a droite de chaque vetement le retire du panier et le
///         total general est mis a jour
///  - #4 : aucun autre bouton d'action (pas de paiement) : la seule commande
///         de l'ecran est la croix de retrait.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key, this.cartService});

  /// Injectable pour les tests.
  final CartService? cartService;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late final CartService _service = widget.cartService ?? CartService();

  /// Critere #3 : retrait d'un produit du panier.
  Future<void> _remove(String userId, CartItem item) async {
    try {
      await _service.removeItem(userId, item.id);
    } catch (e) {
      debugPrint('[PANIER] Erreur lors du retrait : $e');
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              backgroundColor: AppTheme.danger,
              content: Text('Impossible de retirer ce vetement'),
            ),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String userId = context.select<SessionProvider, String>(
      (SessionProvider s) => s.userId,
    );

    return StreamBuilder<List<CartItem>>(
      stream: _service.watchItems(userId),
      builder: (BuildContext context, AsyncSnapshot<List<CartItem>> snapshot) {
        if (snapshot.hasError) {
          return const EmptyState(
            icon: Icons.cloud_off,
            message: 'Impossible de charger le panier',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final List<CartItem> items = snapshot.data ?? <CartItem>[];

        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.shopping_basket_outlined,
            message: 'Votre panier est vide',
          );
        }

        return Column(
          children: <Widget>[
            // Critere #1 : la liste des vetements du panier.
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 12, bottom: 16),
                itemCount: items.length,
                itemBuilder: (BuildContext context, int index) {
                  final CartItem item = items[index];

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 7, 20, 7),
                    child: BrutalBox(
                      padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
                      child: Row(
                        children: <Widget>[
                          ClotheImage(
                            url: item.imageUrl,
                            width: 66,
                            height: 66,
                            padding: const EdgeInsets.all(4),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.h2,
                                ),
                                const SizedBox(height: 7),
                                Row(
                                  children: <Widget>[
                                    BrutalTag(
                                      label: 'Taille ${item.size}',
                                      compact: true,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      Formatters.price(item.price),
                                      style: AppTheme.price.copyWith(
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Critere #3 : la croix retire le produit.
                          IconButton(
                            icon: const Icon(Icons.close),
                            color: AppTheme.danger,
                            iconSize: 22,
                            tooltip: 'Retirer du panier',
                            onPressed: () => _remove(userId, item),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Critere #2 : le total general (recalcule a chaque changement).
            // Critere #4 : aucun bouton d'action supplementaire ici.
            _CartTotal(
              total: CartService.total(items),
              count: items.length,
            ),
          ],
        );
      },
    );
  }
}

/// Bandeau affichant le total general du panier.
class _CartTotal extends StatelessWidget {
  const _CartTotal({required this.total, required this.count});

  final double total;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.ink,
        border: Border(top: AppTheme.side),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Total',
                    style: AppTheme.label.copyWith(color: AppTheme.canvas),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    count > 1 ? '$count pieces' : '$count piece',
                    style: AppTheme.body.copyWith(
                      color: AppTheme.canvas.withValues(alpha: 0.7),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.yellow,
                  border: AppTheme.border,
                  borderRadius: BorderRadius.circular(AppTheme.pill),
                ),
                child: Text(
                  Formatters.price(total),
                  style: AppTheme.price.copyWith(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
