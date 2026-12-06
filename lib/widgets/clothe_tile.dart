import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/clothe.dart';
import 'brutal/brutal_box.dart';
import 'clothe_image.dart';

/// Ligne de la liste des vetements (US#2 - critere #4).
///
/// Affiche une image, un titre, la taille et le prix.
class ClotheTile extends StatelessWidget {
  const ClotheTile({super.key, required this.clothe, this.onTap});

  final Clothe clothe;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 7, 20, 7),
      child: BrutalBox(
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            // Critere #4 : l'image du vetement.
            ClotheImage(
              url: clothe.imageUrl,
              width: 76,
              height: 76,
              padding: const EdgeInsets.all(5),
            ),
            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Critere #4 : le titre.
                  Text(
                    clothe.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.h2,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      // Critere #4 : la taille.
                      BrutalTag(label: 'Taille ${clothe.size}', compact: true),
                      if (clothe.brand.isNotEmpty) ...<Widget>[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            clothe.brand,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.bodyMuted.copyWith(fontSize: 13),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // Critere #4 : le prix.
            Text(Formatters.price(clothe.price), style: AppTheme.price),
          ],
        ),
      ),
    );
  }
}
