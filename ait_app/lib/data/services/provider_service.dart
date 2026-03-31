import '../models/user_model.dart';
import '../../core/constants/api_constants.dart';
import 'api_service.dart';

/// Service pour la gestion des techniciens (Providers)
class ProviderService {
  final ApiService _apiService = ApiService();

  /// Liste de tous les techniciens
  Future<List<UserModel>> getAllProviders() async {
    final response = await _apiService.get(ApiConstants.providers);
    if (response is List) {
      return response.map((json) => UserModel.fromJson(json)).toList();
    }
    return [];
  }

  /// Liste des techniciens disponibles
  Future<List<UserModel>> getAvailableProviders() async {
    final response = await _apiService.get(ApiConstants.availableProviders);
    if (response is List) {
      return response.map((json) => UserModel.fromJson(json)).toList();
    }
    return [];
  }

  /// Top N techniciens les mieux notés
  Future<List<UserModel>> getTopRatedProviders(int limit) async {
    final endpoint = ApiConstants.topRatedProviders(limit);
    final response = await _apiService.get(endpoint);
    if (response is List) {
      return response.map((json) => UserModel.fromJson(json)).toList();
    }
    return [];
  }

  /// Modifier sa disponibilité
  Future<UserModel> setAvailability(int providerId, bool isAvailable) async {
    final endpoint = ApiConstants.setAvailability(providerId, isAvailable);
    final response = await _apiService.put(endpoint);
    return UserModel.fromJson(response);
  }

  /// Créer un technicien (Admin)
  Future<UserModel> createProvider(UserModel user) async {
    // Force role TECHNICIEN
    final body = user.copyWith(role: 'TECHNICIEN').toJson();
    final response = await _apiService.post(ApiConstants.providers, body: body);
    return UserModel.fromJson(response);
  }

  /// Obtenir un technicien par ID
  Future<UserModel> getProviderById(int id) async {
    final endpoint = ApiConstants.providerById(id);
    final response = await _apiService.get(endpoint);
    return UserModel.fromJson(response);
  }
  
  /// Supprimer/Désactiver un technicien (Admin)
  Future<void> deleteProvider(int id) async {
    final endpoint = ApiConstants.deleteProvider(id);
    await _apiService.delete(endpoint);
  }
}
