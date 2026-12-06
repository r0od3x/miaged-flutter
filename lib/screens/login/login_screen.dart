import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/brutal/brutal_box.dart';
import '../../widgets/brutal/brutal_button.dart';

/// US#1 : [MVP] Interface de login.
///
/// Criteres d'acceptation couverts :
///  - #1 : headerBar avec le nom de l'application, deux champs, un bouton
///  - #2 : les champs sont "Login" et "Password"
///  - #3 : le champ password est obfusque
///  - #4 : le libelle du bouton est "Se connecter"
///  - #5 : verification en base ; si l'utilisateur existe il est redirige vers
///         la page suivante, sinon un log est affiche dans la console et
///         l'application reste fonctionnelle
///  - #6 : avec les deux champs vides, l'application reste fonctionnelle
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const String route = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Critere #5 : verification en base au clic sur "Se connecter".
  ///
  /// Aucune navigation explicite n'est necessaire : `MiagedApp` observe
  /// l'etat de la session et bascule sur la page suivante des que
  /// l'utilisateur est connecte.
  Future<void> _submit() async {
    // Critere #6 : les champs vides sont rejetes sans casser l'application.
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    final SessionProvider session = context.read<SessionProvider>();
    final bool success = await session.signIn(
      _loginController.text.trim(),
      _passwordController.text,
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.danger,
            content: Text(session.error ?? 'Connexion impossible'),
          ),
        );
    }
  }

  String? _required(String? value, String message) {
    return (value == null || value.trim().isEmpty) ? message : null;
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoading = context.select<SessionProvider, bool>(
      (SessionProvider s) => s.isLoading,
    );

    return Scaffold(
      // Critere #1 : headerBar contenant le nom de l'application.
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 26,
              height: 26,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: AppTheme.yellow,
                border: AppTheme.border,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const Text(AppConstants.appName),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const _LoginHero(),
                    const SizedBox(height: 26),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: BrutalBox(
                        padding: const EdgeInsets.fromLTRB(4, 22, 4, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            // Critere #2 : premier champ de saisie.
                            AppTextField(
                              label: 'Login',
                              controller: _loginController,
                              enabled: !isLoading,
                              textInputAction: TextInputAction.next,
                              validator: (String? v) =>
                                  _required(v, 'Login requis'),
                            ),

                            // Criteres #2 et #3 : second champ, obfusque.
                            AppTextField(
                              label: 'Password',
                              controller: _passwordController,
                              obscure: true,
                              enabled: !isLoading,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _submit(),
                              validator: (String? v) =>
                                  _required(v, 'Password requis'),
                            ),

                            const SizedBox(height: 14),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              // Critere #4 : libelle du bouton.
                              child: BrutalButton(
                                label: 'Se connecter',
                                color: AppTheme.pink,
                                busy: isLoading,
                                onPressed: _submit,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bandeau d'accroche de la page de connexion.
class _LoginHero extends StatelessWidget {
  const _LoginHero();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppTheme.yellow,
              border: AppTheme.border,
              borderRadius: BorderRadius.circular(AppTheme.pill),
              boxShadow: AppTheme.shadow(dx: 5, dy: 5),
            ),
            child: const Icon(Icons.checkroom, size: 44, color: AppTheme.ink),
          ),
          const SizedBox(height: 22),
          Text(
            'La seconde main,\nsans detour.',
            style: AppTheme.display,
          ),
          const SizedBox(height: 10),
          Text(
            'Connectez-vous pour parcourir le vestiaire '
            'et vendre vos pieces.',
            style: AppTheme.bodyMuted,
          ),
        ],
      ),
    );
  }
}
