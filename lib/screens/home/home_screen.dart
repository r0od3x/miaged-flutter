import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/brutal/brutal_nav_bar.dart';
import '../buy/buy_screen.dart';
import '../cart/cart_screen.dart';
import '../profile/profile_screen.dart';

/// Coquille de navigation affichee une fois l'utilisateur connecte.
///
/// US#2 - critere #1 : BottomNavigationBar a trois entrees
/// (Acheter / Panier / Profil) avec leurs icones.
/// US#2 - critere #2 : l'entree courante se distingue nettement : son icone
/// est posee dans une pastille jaune bordee de noir (voir [BrutalNavBar]).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const String route = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const List<String> _titles = <String>[
    'Acheter',
    'Mon panier',
    'Mon profil',
  ];

  /// Accroche affichee sous le titre de chaque onglet.
  static const List<String> _subtitles = <String>[
    'Le vestiaire du jour',
    'Vos pieces reservees',
    'Vos informations',
  ];

  static const List<Widget> _pages = <Widget>[
    BuyScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  static const List<BrutalNavItem> _items = <BrutalNavItem>[
    BrutalNavItem(label: 'Acheter', icon: Icons.storefront_outlined,
        activeIcon: Icons.storefront),
    BrutalNavItem(label: 'Panier', icon: Icons.shopping_basket_outlined,
        activeIcon: Icons.shopping_basket),
    BrutalNavItem(label: 'Profil', icon: Icons.person_outline,
        activeIcon: Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(_titles[_index], style: AppTheme.h1),
            const SizedBox(height: 2),
            Text(
              _subtitles[_index],
              style: AppTheme.bodyMuted.copyWith(fontSize: 13),
            ),
          ],
        ),
      ),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BrutalNavBar(
        index: _index,
        onChanged: (int i) => setState(() => _index = i),
        items: _items,
      ),
    );
  }
}
