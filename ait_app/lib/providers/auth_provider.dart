import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../data/services/user_service.dart';
import '../core/utils/shared_prefs.dart';
import '../data/services/api_service.dart';

/// Provider gérant l'état de l'authentification et du profil utilisateur
class AuthProvider extends ChangeNotifier {
  final UserService _userService = UserService();
  
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  /// Vérifier au lancement si une session existe
  Future<bool> checkSession() async {
    _isLoading = true;
    notifyListeners();

    try {
      final isLoggedIn = await SharedPrefs.isLoggedIn();
      if (isLoggedIn) {
        final userId = await SharedPrefs.getUserId();
        if (userId != null) {
          // On recharge le profil depuis l'API pour être à jour
          _user = await _userService.getUserById(userId);
          
          if (_user?.isActive == false) {
             await logout(); // Sécurité si compte désactivé entre temps
             return false;
          }
        }
      }
    } catch (e) {
      _error = 'Erreur lors de la récupération de session: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return isAuthenticated;
  }

  /// Connexion
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final loggedInUser = await _userService.login(email, password);
      if (loggedInUser != null) {
        _user = loggedInUser;
        await SharedPrefs.saveSession(
          userId: _user!.id!,
          role: _user!.role,
          username: _user!.username,
          fullName: _user!.fullName,
          email: _user!.email,
        );
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Une erreur est survenue lors de la connexion ($e)';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// Inscription
  Future<bool> register(UserModel user) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 1. Vérifier si l'email existe
      final emailExists = await _userService.checkEmailExists(user.email);
      if (emailExists) {
        _error = 'Cet e-mail est déjà utilisé.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // 2. Créer le compte
      await _userService.register(user);
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = 'Erreur: ${e.message}';
    } catch (e) {
      _error = 'Impossible de créer le compte: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// Mettre à jour le profil (dont la disponibilité pour technicien)
  Future<bool> updateProfile(UserModel upUser) async {
     _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _user = await _userService.updateUser(upUser.id!, upUser);
       // Mise à jour de Session local si nom/email a changé (optionnel)
       await SharedPrefs.saveSession(
          userId: _user!.id!,
          role: _user!.role,
          username: _user!.username,
          fullName: _user!.fullName,
          email: _user!.email,
        );
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Erreur de mise à jour';
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// Basculer la disponibilité (Technicien)
  Future<bool> toggleAvailability(bool isAvailable) async {
    if (_user == null || _user!.id == null) return false;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _userService.setAvailability(_user!.id!, isAvailable);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Impossible de changer la disponibilité';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Déconnexion
  Future<void> logout() async {
    await SharedPrefs.clearSession();
    _user = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
