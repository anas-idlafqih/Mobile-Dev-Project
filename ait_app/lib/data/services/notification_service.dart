import '../models/notification_model.dart';
import '../../core/constants/api_constants.dart';
import 'api_service.dart';

/// Service pour la gestion des notifications
class NotificationService {
  final ApiService _apiService = ApiService();

  /// Obtenir toutes les notifications d'un utilisateur
  Future<List<NotificationModel>> getUserNotifications(int userId) async {
    final endpoint = ApiConstants.notificationsByUser(userId);
    final response = await _apiService.get(endpoint);
    if (response is List) {
      return response.map((json) => NotificationModel.fromJson(json)).toList();
    }
    return [];
  }

  /// Obtenir les notifications non lues
  Future<List<NotificationModel>> getUnreadNotifications(int userId) async {
    final endpoint = ApiConstants.unreadNotifications(userId);
    final response = await _apiService.get(endpoint);
    if (response is List) {
      return response.map((json) => NotificationModel.fromJson(json)).toList();
    }
    return [];
  }

  /// Marquer une notification comme lue
  Future<NotificationModel> markAsRead(int id) async {
    final endpoint = ApiConstants.markNotificationRead(id);
    final response = await _apiService.put(endpoint);
    return NotificationModel.fromJson(response);
  }

  /// Tout marquer comme lu pour un utilisateur
  Future<void> markAllAsRead(int userId) async {
    final endpoint = ApiConstants.markAllRead(userId);
    await _apiService.put(endpoint);
  }

  /// Supprimer une notification
  Future<void> deleteNotification(int id) async {
    final endpoint = ApiConstants.deleteNotification(id);
    await _apiService.delete(endpoint);
  }
}
