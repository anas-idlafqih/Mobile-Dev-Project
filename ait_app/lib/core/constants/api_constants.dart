import 'package:flutter/foundation.dart' show kIsWeb;

/// Constantes API pour l'application AIT
class ApiConstants {
  ApiConstants._();

  /// Base URL — Web -> localhost, Android Emulator -> 10.0.2.2
  static const String baseUrl = kIsWeb ? 'http://localhost:8080/api' : 'http://10.0.2.2:8080/api';

  // ── USERS ──
  static const String users = '/users';
  static String userById(int id) => '/users/$id';
  static String userByEmail(String email) => '/users/email/$email';
  static String checkEmail(String email) => '/users/check/email/$email';
  static String deactivateUser(int id) => '/users/$id/deactivate';
  static String activateUser(int id) => '/users/$id/activate';

  // ── TICKETS ──
  static const String tickets = '/tickets';
  static String ticketById(int id) => '/tickets/$id';
  static String ticketsByClient(int clientId) => '/tickets/client/$clientId';
  static String ticketsByTechnician(int techId) => '/tickets/technician/$techId';
  static String ticketsByStatus(String status) => '/tickets/status/$status';
  static String assignTicket(int ticketId, int techId) => '/tickets/$ticketId/assign/$techId';
  static String acceptDirectTicket(int id) => '/tickets/$id/accept-direct';
  static String declineDirectTicket(int id) => '/tickets/$id/decline-direct';
  static String resolveTicket(int id) => '/tickets/$id/resolve';
  static String startTicket(int id) => '/tickets/$id/start-mission';
  static String openForBids(int id) => '/tickets/$id/open-for-bids';
  static String closeTicket(int id) => '/tickets/$id/close';
  static String deleteTicket(int id) => '/tickets/$id';

  // ── PROVIDERS (Techniciens) ──
  static const String providers = '/users'; // All users, filtered locally if needed
  static String providerById(int id) => '/users/$id';
  static const String availableProviders = '/users/available-technicians';
  static String topRatedProviders(int limit) => '/providers/top-rated/$limit'; // Still imaginary placeholder
  static String providersByCity(String city) => '/providers/city/$city'; // Still imaginary placeholder
  static String setAvailability(int id, bool available) => '/users/$id/availability?status=$available';
  static String deleteProvider(int id) => '/users/$id';
  static const String searchProviders = '/providers/search';

  // ── OFFERS (Bidding) ──
  static const String offers = '/tickets/offers';
  static String offersForTicket(int ticketId) => '/tickets/offers/ticket/$ticketId';
  static String offersByTechnician(int techId) => '/tickets/offers/technician/$techId';
  static String acceptOffer(int offerId) => '/tickets/offers/$offerId/accept';
  static String rejectOffer(int offerId) => '/tickets/offers/$offerId/reject';


  // ── NOTIFICATIONS ──
  static String notificationsByUser(int userId) => '/notifications/user/$userId';
  static String unreadNotifications(int userId) => '/notifications/user/$userId/unread';
  static String markNotificationRead(int id) => '/notifications/$id/read';
  static String markAllRead(int userId) => '/notifications/user/$userId/read-all';
  static String deleteNotification(int id) => '/notifications/$id';

  // ── PAYMENTS ──
  static const String payments = '/payments';
  static String paymentsByUser(int userId) => '/payments/user/$userId';
  static String processPayment(int id) => '/payments/$id/process';
  static String cancelPayment(int id) => '/payments/$id/cancel';

  // ── RATINGS ──
  static String rateProvider(int clientId, int providerId) =>
      '/ratings/client/$clientId/provider/$providerId';
  static String rateClient(int providerId, int clientId) =>
      '/ratings/provider/$providerId/client/$clientId';
  static String providerRating(int providerId) => '/ratings/provider/$providerId';
  static String clientRating(int clientId) => '/ratings/client/$clientId';

  // ── DASHBOARD ──
  static const String dashboardStats = '/dashboard/stats';
  static const String totalTickets = '/dashboard/tickets/total';
  static const String openTickets = '/dashboard/tickets/open';
  static const String resolvedTickets = '/dashboard/tickets/resolved';
  static const String totalRevenue = '/dashboard/revenue/total';
  static const String totalClients = '/dashboard/users/clients';
  static const String totalProviders = '/dashboard/users/providers';
}
