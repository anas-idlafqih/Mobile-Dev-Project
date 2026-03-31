import 'package:shared_preferences/shared_preferences.dart';

/// Gestionnaire de session locale via SharedPreferences
class SharedPrefs {
  SharedPrefs._();

  // Clés de stockage
  static const String _keyUserId = 'userId';
  static const String _keyUserRole = 'userRole';
  static const String _keyUserName = 'userName';
  static const String _keyUserFullName = 'userFullName';
  static const String _keyUserEmail = 'userEmail';
  static const String _keyIsLoggedIn = 'isLoggedIn';

  /// Sauvegarder la session utilisateur après login
  static Future<void> saveSession({
    required int userId,
    required String role,
    required String username,
    required String fullName,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, userId);
    await prefs.setString(_keyUserRole, role);
    await prefs.setString(_keyUserName, username);
    await prefs.setString(_keyUserFullName, fullName);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setBool(_keyIsLoggedIn, true);
  }

  /// Récupérer l'ID utilisateur
  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUserId);
  }

  /// Récupérer le rôle utilisateur
  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserRole);
  }

  /// Récupérer le nom d'utilisateur
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  /// Récupérer le nom complet
  static Future<String?> getUserFullName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserFullName);
  }

  /// Récupérer l'email
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail);
  }

  /// Vérifier si l'utilisateur est connecté
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  /// Effacer la session (déconnexion)
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  /// Récupérer toutes les infos de session d'un coup
  static Future<Map<String, dynamic>> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'userId': prefs.getInt(_keyUserId),
      'role': prefs.getString(_keyUserRole),
      'username': prefs.getString(_keyUserName),
      'fullName': prefs.getString(_keyUserFullName),
      'email': prefs.getString(_keyUserEmail),
      'isLoggedIn': prefs.getBool(_keyIsLoggedIn) ?? false,
    };
  }
}
