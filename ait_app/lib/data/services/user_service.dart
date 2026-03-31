import 'dart:convert';
import '../models/user_model.dart';
import '../../core/constants/api_constants.dart';
import 'api_service.dart';

/// Service pour la gestion des utilisateurs (Authentification & Profil)
class UserService {
  final ApiService _apiService = ApiService();

  /// Connexion: chercher l'utilisateur par e-mail
  Future<UserModel?> login(String email, String password) async {
    try {
      final endpoint = ApiConstants.userByEmail(email);
      final response = await _apiService.get(endpoint);
      
      if (response != null) {
        final user = UserModel.fromJson(response);
        // Vérification du mot de passe simulée côté client (car pas de /login côté Spring)
        if (user.password == password) {
          if (user.isActive == false) {
             throw ApiException('Votre compte a été désactivé');
          }
          return user;
        } else {
          throw ApiException('Mot de passe incorrect');
        }
      }
      return null;
    } catch (e) {
      if (e is ApiException && e.statusCode == 404) {
        throw ApiException('Aucun compte trouvé avec cet e-mail');
      }
      rethrow;
    }
  }

  /// Créer un compte utilisateur (Client ou Technicien)
  Future<UserModel> register(UserModel user) async {
    final endpoint = ApiConstants.users;
    final response = await _apiService.post(endpoint, body: user.toJson());
    return UserModel.fromJson(response);
  }

  /// Vérifier si un e-mail existe déjà
  Future<bool> checkEmailExists(String email) async {
    try {
      final endpoint = ApiConstants.checkEmail(email);
      final response = await _apiService.get(endpoint);
      return response == true;
    } catch (e) {
      return false;
    }
  }

  /// Obtenir tous les utilisateurs
  Future<List<UserModel>> getAllUsers() async {
    final endpoint = ApiConstants.users;
    final response = await _apiService.get(endpoint);
    if (response is List) {
      return response.map((json) => UserModel.fromJson(json)).toList();
    }
    return [];
  }

  /// Obtenir le profil par ID
  Future<UserModel> getUserById(int id) async {
    final endpoint = ApiConstants.userById(id);
    final response = await _apiService.get(endpoint);
    return UserModel.fromJson(response);
  }

  /// Mettre à jour le profil
  Future<UserModel> updateUser(int id, UserModel user) async {
    final endpoint = ApiConstants.userById(id);
    final response = await _apiService.put(endpoint, body: user.toJson());
    return UserModel.fromJson(response);
  }

  /// Toggle availability status
  Future<UserModel> setAvailability(int id, bool available) async {
    final endpoint = ApiConstants.setAvailability(id, available);
    final response = await _apiService.put(endpoint);
    return UserModel.fromJson(response);
  }

  /// Get available technicians
  Future<List<UserModel>> getAvailableTechnicians() async {
    final endpoint = ApiConstants.availableProviders;
    final response = await _apiService.get(endpoint);
    if (response is List) {
      return response.map((data) => UserModel.fromJson(data)).toList();
    }
    return [];
  }
}
