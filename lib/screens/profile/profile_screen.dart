import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/app_user.dart';
import '../../providers/session_provider.dart';
import '../../services/user_service.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/brutal/brutal_box.dart';
import '../../widgets/brutal/brutal_button.dart';
import '../../widgets/empty_state.dart';
import '../add_clothe/add_clothe_screen.dart';

/// US#5 : [MVP] Profil utilisateur (onglet "Profil").
///
/// Criteres d'acceptation couverts :
///  - #1 : les informations sont recuperees en base de donnees
///  - #2 : login (readonly), password (obfusque), anniversaire, adresse,
///         code postal (clavier numerique, chiffres uniquement), ville
///  - #3 : un bouton "Valider" sauvegarde les donnees en base
///  - #4 : un bouton "Se deconnecter" ramene a la page de login
///
/// Porte egalement le bouton d'acces a US#6 (ajout d'un vetement).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.userService});

  /// Injectable pour les tests.
  final UserService? userService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final UserService _userService = widget.userService ?? UserService();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _login = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _birthday = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _postalCode = TextEditingController();
  final TextEditingController _city = TextEditingController();

  AppUser? _user;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    _birthday.dispose();
    _address.dispose();
    _postalCode.dispose();
    _city.dispose();
    super.dispose();
  }

  /// Critere #1 : lecture des informations en base de donnees.
  Future<void> _load() async {
    final String userId = context.read<SessionProvider>().userId;

    try {
      final AppUser? user = await _userService.getById(userId);

      if (user != null) {
        _login.text = user.login;
        _password.text = user.password;
        _birthday.text = user.birthday;
        _address.text = user.address;
        _postalCode.text = user.postalCode;
        _city.text = user.city;
      }

      if (mounted) {
        setState(() {
          _user = user;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('[PROFIL] Erreur de chargement : $e');
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  /// Critere #3 : sauvegarde du profil en base.
  Future<void> _save() async {
    final AppUser? current = _user;
    if (current == null || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    String message = 'Profil enregistre';
    Color background = AppTheme.ink;

    try {
      await context.read<SessionProvider>().updateProfile(
            current.copyWith(
              password: _password.text,
              birthday: _birthday.text.trim(),
              address: _address.text.trim(),
              postalCode: _postalCode.text.trim(),
              city: _city.text.trim(),
            ),
          );
    } catch (e) {
      debugPrint('[PROFIL] Erreur de sauvegarde : $e');
      message = 'Impossible d enregistrer le profil';
      background = AppTheme.danger;
    }

    if (!mounted) {
      return;
    }

    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: background),
      );
  }

  /// Confort de saisie pour l'anniversaire.
  Future<void> _pickBirthday() async {
    final DateTime initial =
        Formatters.tryParseDate(_birthday.text) ?? DateTime(1995);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      _birthday.text = Formatters.date(picked);
    }
  }

  void _openAddClothe() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AddClotheScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final AppUser? user = _user;

    if (user == null) {
      return const EmptyState(
        icon: Icons.person_off_outlined,
        message: 'Impossible de charger le profil',
      );
    }

    final bool busy = _saving;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.only(top: 18, bottom: 28),
        children: <Widget>[
          _ProfileHeader(user: user),
          const SizedBox(height: 22),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: BrutalBox(
              padding: const EdgeInsets.fromLTRB(0, 16, 0, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                    child: Text('Mes informations', style: AppTheme.h2),
                  ),

                  // Critere #2 : le login est en lecture seule.
                  AppTextField(
                    label: 'Login',
                    controller: _login,
                    readOnly: true,
                  ),

                  // Critere #2 : le password est obfusque.
                  AppTextField(
                    label: 'Password',
                    controller: _password,
                    obscure: true,
                    enabled: !busy,
                    validator: (String? v) =>
                        (v == null || v.isEmpty) ? 'Password requis' : null,
                  ),

                  AppTextField(
                    label: 'Anniversaire',
                    controller: _birthday,
                    enabled: !busy,
                    keyboardType: TextInputType.datetime,
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_today, size: 19),
                      color: AppTheme.ink,
                      tooltip: 'Choisir une date',
                      onPressed: busy ? null : _pickBirthday,
                    ),
                  ),

                  AppTextField(
                    label: 'Adresse',
                    controller: _address,
                    enabled: !busy,
                  ),

                  // Critere #2 : clavier numerique, chiffres uniquement.
                  AppTextField(
                    label: 'Code Postal',
                    controller: _postalCode,
                    digitsOnly: true,
                    enabled: !busy,
                  ),

                  AppTextField(
                    label: 'Ville',
                    controller: _city,
                    enabled: !busy,
                  ),

                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    // Critere #3 : bouton "Valider".
                    child: BrutalButton(
                      label: 'Valider',
                      busy: busy,
                      onPressed: _save,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 26),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // US#6 : acces au formulaire d'ajout d'un vetement.
                BrutalButton(
                  label: 'Ajouter un vetement',
                  icon: Icons.add,
                  color: AppTheme.pink,
                  onPressed: busy ? null : _openAddClothe,
                ),
                const SizedBox(height: 14),

                // Critere #4 : bouton "Se deconnecter".
                BrutalGhostButton(
                  label: 'Se deconnecter',
                  icon: Icons.logout,
                  onPressed: busy
                      ? null
                      : () => context.read<SessionProvider>().signOut(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte d'identite en haut du profil.
///
/// Le login n'y est pas repete : il est deja porte par le champ "Login".
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final String initial =
        user.login.isEmpty ? '?' : user.login.substring(0, 1).toUpperCase();

    final String location = <String>[user.postalCode, user.city]
        .where((String s) => s.trim().isNotEmpty)
        .join(' ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.yellow,
              border: AppTheme.border,
              borderRadius: BorderRadius.circular(AppTheme.pill),
              boxShadow: AppTheme.shadow(dx: 4, dy: 4),
            ),
            child: Text(
              initial,
              style: AppTheme.display.copyWith(fontSize: 30),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text('Bonjour', style: AppTheme.bodyMuted),
                const SizedBox(height: 2),
                Text(
                  location.isEmpty ? 'Profil MIAGED' : location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.h1.copyWith(fontSize: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
