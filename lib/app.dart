import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/session_provider.dart';
import 'screens/home/home_screen.dart';
import 'screens/login/login_screen.dart';

/// Racine de l'application : injection des providers et theme global.
class MiagedApp extends StatelessWidget {
  const MiagedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <ChangeNotifierProvider<SessionProvider>>[
        ChangeNotifierProvider<SessionProvider>(
          create: (_) => SessionProvider(),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _RootRouter(),
      ),
    );
  }
}

/// Affiche le login tant que personne n'est connecte, sinon la coquille
/// de navigation. Gere donc US#1 - critere #5 et US#5 - critere #4.
class _RootRouter extends StatelessWidget {
  const _RootRouter();

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn =
        context.select<SessionProvider, bool>((SessionProvider s) => s.isLoggedIn);

    return isLoggedIn ? const HomeScreen() : const LoginScreen();
  }
}
