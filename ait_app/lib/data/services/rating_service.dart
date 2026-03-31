import '../../core/constants/api_constants.dart';
import 'api_service.dart';

/// Service pour la gestion des évaluations/notes (Ratings)
class RatingService {
  final ApiService _apiService = ApiService();

  /// Client note un technicien
  Future<void> rateProvider({
    required int clientId,
    required int providerId,
    required double rating,
    required String comment,
  }) async {
    // Appel POST avec query params comme défini dans l'API Spring Boot
    final endpoint = '${ApiConstants.rateProvider(clientId, providerId)}?rating=$rating&comment=$comment';
    await _apiService.post(endpoint, body: {}); 
  }

  /// Technicien note un client
  Future<void> rateClient({
    required int providerId,
    required int clientId,
    required double rating,
    required String comment,
  }) async {
    final endpoint = '${ApiConstants.rateClient(providerId, clientId)}?rating=$rating&comment=$comment';
    await _apiService.post(endpoint, body: {});
  }

  /// Obtenir la note moyenne d'un technicien (retourne un String ou Double, on parse en double)
  Future<double> getProviderAverageRating(int providerId) async {
    try {
      final endpoint = ApiConstants.providerRating(providerId);
      final response = await _apiService.get(endpoint);
      if (response != null) {
        return double.tryParse(response.toString()) ?? 0.0;
      }
      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  /// Obtenir la note d'un client
  Future<double> getClientRating(int clientId) async {
    try {
      final endpoint = ApiConstants.clientRating(clientId);
      final response = await _apiService.get(endpoint);
      if (response != null) {
        return double.tryParse(response.toString()) ?? 0.0;
      }
      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }
}
