import '../models/ticket_model.dart';
import '../../core/constants/api_constants.dart';
import 'api_service.dart';

/// Service pour la gestion des tickets
class TicketService {
  final ApiService _apiService = ApiService();

  /// Obtenir tous les tickets (Admin)
  Future<List<TicketModel>> getAllTickets() async {
    final response = await _apiService.get(ApiConstants.tickets);
    if (response is List) {
      return response.map((json) => TicketModel.fromJson(json)).toList();
    }
    return [];
  }

  /// Obtenir les tickets d'un client
  Future<List<TicketModel>> getClientTickets(int clientId) async {
    final endpoint = ApiConstants.ticketsByClient(clientId);
    final response = await _apiService.get(endpoint);
    if (response is List) {
      return response.map((json) => TicketModel.fromJson(json)).toList();
    }
    return [];
  }

  /// Obtenir les tickets assignés à un technicien
  Future<List<TicketModel>> getTechnicianTickets(int techId) async {
    final endpoint = ApiConstants.ticketsByTechnician(techId);
    final response = await _apiService.get(endpoint);
    if (response is List) {
      return response.map((json) => TicketModel.fromJson(json)).toList();
    }
    return [];
  }

  /// Filtrer par statut
  Future<List<TicketModel>> getTicketsByStatus(String status) async {
    final endpoint = ApiConstants.ticketsByStatus(status);
    final response = await _apiService.get(endpoint);
    if (response is List) {
      return response.map((json) => TicketModel.fromJson(json)).toList();
    }
    return [];
  }

  /// Obtenir un ticket par ID
  Future<TicketModel> getTicketById(int id) async {
    final endpoint = ApiConstants.ticketById(id);
    final response = await _apiService.get(endpoint);
    return TicketModel.fromJson(response);
  }

  /// Créer un nouveau ticket
  Future<TicketModel> createTicket(TicketModel ticket) async {
    final response = await _apiService.post(ApiConstants.tickets, body: ticket.toJson());
    return TicketModel.fromJson(response);
  }

  /// Assigner un technicien au ticket
  Future<TicketModel> assignTicket(int ticketId, int techId) async {
    final endpoint = ApiConstants.assignTicket(ticketId, techId);
    final response = await _apiService.put(endpoint);
    return TicketModel.fromJson(response);
  }

  /// Résoudre un ticket
  Future<TicketModel> resolveTicket(int id, String resolution) async {
    final endpoint = ApiConstants.resolveTicket(id);
    // On doit envoyer la résolution; en fonction de l'API il peut falloir formater differemment
    // On suppose que l'API attend un objet JSON avec la clé 'resolution'
    // ou qu'il permet un String directement. Si Spring attend un String pur dans le body, on 
    // l'encapsule dans _apiService.put(..., body: {'resolution': resolution}) si le backend 
    // accepte un JSON, sinon on pourrait avoir besoin d'un PUT custom.
    final response = await _apiService.put(endpoint, body: {'resolution': resolution});
    return TicketModel.fromJson(response);
  }

  /// Fermer un ticket
  Future<TicketModel> closeTicket(int id) async {
    final endpoint = ApiConstants.closeTicket(id);
    final response = await _apiService.put(endpoint);
    return TicketModel.fromJson(response);
  }

  // ── OFFERS (Assistance Bidding) ──
  
  /// Get all offers for a specific ticket
  Future<List<dynamic>> getOffersForTicket(int ticketId) async {
    final endpoint = ApiConstants.offersForTicket(ticketId);
    final response = await _apiService.get(endpoint);
    if (response is List) {
      return response; // We will parse using TicketOfferModel in Provider
    }
    return [];
  }

  /// Create a new offer on a ticket
  Future<dynamic> submitOffer(Map<String, dynamic> offerJson) async {
    return await _apiService.post(ApiConstants.offers, body: offerJson);
  }

  /// Accept an offer
  Future<dynamic> acceptOffer(int offerId) async {
    final endpoint = ApiConstants.acceptOffer(offerId);
    return await _apiService.put(endpoint);
  }

  /// Reject an individual offer
  Future<dynamic> rejectOffer(int offerId) async {
    final endpoint = ApiConstants.rejectOffer(offerId);
    return await _apiService.put(endpoint);
  }

  /// Technician starts working (ASSIGNED -> IN_PROGRESS)
  Future<TicketModel> startMission(int ticketId) async {
    final endpoint = ApiConstants.startTicket(ticketId);
    final response = await _apiService.put(endpoint);
    return TicketModel.fromJson(response);
  }

  /// Technician accepts a Direct Request
  Future<TicketModel> acceptDirectRequest(int ticketId) async {
    final endpoint = ApiConstants.acceptDirectTicket(ticketId);
    final response = await _apiService.put(endpoint);
    return TicketModel.fromJson(response);
  }

  /// Technician declines a Direct Request
  Future<TicketModel> declineDirectRequest(int ticketId) async {
    final endpoint = ApiConstants.declineDirectTicket(ticketId);
    final response = await _apiService.put(endpoint);
    return TicketModel.fromJson(response);
  }
}
