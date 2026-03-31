import '../models/payment_model.dart';
import '../../core/constants/api_constants.dart';
import 'api_service.dart';

/// Service pour la gestion des paiements
class PaymentService {
  final ApiService _apiService = ApiService();

  /// Créer un paiement
  Future<PaymentModel> createPayment(PaymentModel payment) async {
    final response = await _apiService.post(ApiConstants.payments, body: payment.toJson());
    return PaymentModel.fromJson(response);
  }

  /// Obtenir tous les paiements (Admin)
  Future<List<PaymentModel>> getAllPayments() async {
    final response = await _apiService.get(ApiConstants.payments);
    if (response is List) {
      return response.map((json) => PaymentModel.fromJson(json)).toList();
    }
    return [];
  }

  /// Obtenir l'historique des paiements d'un utilisateur
  Future<List<PaymentModel>> getUserPayments(int userId) async {
    final endpoint = ApiConstants.paymentsByUser(userId);
    final response = await _apiService.get(endpoint);
    if (response is List) {
      return response.map((json) => PaymentModel.fromJson(json)).toList();
    }
    return [];
  }

  /// Traiter/Confirmer un paiement
  Future<PaymentModel> processPayment(int id) async {
    final endpoint = ApiConstants.processPayment(id);
    final response = await _apiService.put(endpoint);
    return PaymentModel.fromJson(response);
  }

  /// Annuler un paiement
  Future<PaymentModel> cancelPayment(int id) async {
    final endpoint = ApiConstants.cancelPayment(id);
    final response = await _apiService.put(endpoint);
    return PaymentModel.fromJson(response);
  }
}
