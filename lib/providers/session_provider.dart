import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

/// Etat de la session : utilisateur connecte, connexion et deconnexion.
class SessionProvider extends ChangeNotifier {
  SessionProvider({
    AuthService? authService,
    UserService? userService,
  })  : _authService = authService ?? AuthService(),
        _userService = userService ?? UserService();

  final AuthService _authService;
  final UserService _userService;

  AppUser? _user;
  bool _loading = false;
  String? _error;

  AppUser? get user => _user;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  /// Identifiant de l'utilisateur connecte (utilise pour le panier).
  String get userId => _user?.id ?? '';

  /// US#1 - critere #5 : verification en base.
  /// Retourne `true` si la connexion a reussi.
  Future<bool> signIn(String login, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final AppUser? found = await _authService.signIn(login, password);

      if (found == null) {
        _error = 'Utilisateur inconnu ou mot de passe incorrect';
        debugPrint('[LOGIN] Echec de connexion pour le login "$login"');
        return false;
      }

      _user = found;
      debugPrint('[LOGIN] Connexion reussie pour "$login"');
      return true;
    } catch (e) {
      // L'application doit rester fonctionnelle quoi qu'il arrive.
      _error = 'Erreur de connexion';
      debugPrint('[LOGIN] Erreur : $e');
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// US#5 - critere #3 : sauvegarde du profil en base.
  Future<void> updateProfile(AppUser updated) async {
    await _userService.update(updated);
    _user = updated;
    notifyListeners();
  }

  /// US#5 - critere #4 : bouton "Se deconnecter".
  void signOut() {
    _user = null;
    _error = null;
    notifyListeners();
  }
}
