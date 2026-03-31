import '../models/dashboard_stats_model.dart';
import '../../core/constants/api_constants.dart';
import 'api_service.dart';

/// Service pour les statistiques du dashboard (Admin)
class DashboardService {
  final ApiService _apiService = ApiService();

  /// Obtenir le Dashboard complet avec toutes les statistiques
  Future<DashboardStatsModel> getDashboardStats() async {
    final response = await _apiService.get(ApiConstants.dashboardStats);
    return DashboardStatsModel.fromJson(response);
  }

  // --- Endpoints individuels si besoin ---

  Future<int> getTotalTickets() async {
    final response = await _apiService.get(ApiConstants.totalTickets);
    return int.tryParse(response.toString()) ?? 0;
  }

  Future<int> getOpenTickets() async {
    final response = await _apiService.get(ApiConstants.openTickets);
    return int.tryParse(response.toString()) ?? 0;
  }

  Future<int> getResolvedTickets() async {
    final response = await _apiService.get(ApiConstants.resolvedTickets);
    return int.tryParse(response.toString()) ?? 0;
  }

  Future<double> getTotalRevenue() async {
    final response = await _apiService.get(ApiConstants.totalRevenue);
    return double.tryParse(response.toString()) ?? 0.0;
  }

  Future<int> getTotalClients() async {
    final response = await _apiService.get(ApiConstants.totalClients);
    return int.tryParse(response.toString()) ?? 0;
  }

  Future<int> getTotalProviders() async {
    final response = await _apiService.get(ApiConstants.totalProviders);
    return int.tryParse(response.toString()) ?? 0;
  }
}
