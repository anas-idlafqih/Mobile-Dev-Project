import 'package:flutter/material.dart';
import '../../data/models/ticket_model.dart';
import '../../data/models/ticket_offer_model.dart';
import '../../data/services/ticket_service.dart';

/// Provider gérant l'état des tickets (Récupération, Création, Filtrage, Offres)
class TicketProvider extends ChangeNotifier {
  final TicketService _ticketService = TicketService();
  
  List<TicketModel> _tickets = [];
  List<TicketOfferModel> _currentOffers = [];
  
  bool _isLoading = false;
  String? _error;
  String _currentFilter = 'ALL'; // ALL, OPEN, IN_PROGRESS, RESOLVED, CLOSED

  List<TicketModel> get tickets => _tickets;
  List<TicketOfferModel> get currentOffers => _currentOffers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentFilter => _currentFilter;

  // Calcul dynamique selon le filtre actuel
  List<TicketModel> get filteredTickets {
    if (_currentFilter == 'ALL') return _tickets;
    return _tickets.where((t) => t.status == _currentFilter).toList();
  }

  void setFilter(String filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Récupérer les tickets du client
  Future<void> loadClientTickets(int clientId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tickets = await _ticketService.getClientTickets(clientId);
      // Tri par date de création descendante (le plus récent en premier)
      _sortTickets();
    } catch (e) {
      _error = 'Erreur de chargement des tickets';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Récupérer les missions assignées au technicien
  Future<void> loadTechnicianTickets(int techId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tickets = await _ticketService.getTechnicianTickets(techId);
      _sortTickets();
    } catch (e) {
      _error = 'Erreur de chargement des missions';
    }

    _isLoading = false;
    notifyListeners();
  }
  
  /// Récupérer tous les tickets (Admin)
  Future<void> loadAllTickets() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tickets = await _ticketService.getAllTickets();
      _sortTickets();
    } catch (e) {
      _error = 'Erreur de chargement de tous les tickets';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Créer un ticket (Client)
  Future<bool> createTicket(TicketModel ticket) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newTicket = await _ticketService.createTicket(ticket);
      _tickets.insert(0, newTicket); // Ajoute en haut de liste
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Impossible de créer la demande';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Résoudre le ticket (Technicien)
  Future<bool> resolveTicket(int ticketId, String resolution) async {
     _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedTicket = await _ticketService.resolveTicket(ticketId, resolution);
      _updateTicketInList(updatedTicket);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Impossible de marquer comme résolu';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Démarrer une mission (Technicien) : ASSIGNED -> IN_PROGRESS
  Future<bool> startMission(int ticketId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedTicket = await _ticketService.startMission(ticketId);
      _updateTicketInList(updatedTicket);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Impossible de démarrer la mission';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Accepter une mission directe (Technicien) : PENDING_ACCEPTANCE -> ASSIGNED
  Future<bool> acceptDirectRequest(int ticketId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedTicket = await _ticketService.acceptDirectRequest(ticketId);
      _updateTicketInList(updatedTicket);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Impossible d\'accepter la mission';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Refuser une mission directe (Technicien) : PENDING_ACCEPTANCE -> OPEN
  Future<bool> declineDirectRequest(int ticketId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedTicket = await _ticketService.declineDirectRequest(ticketId);
      // Remove it from the technician's list since it's declined
      _tickets.removeWhere((t) => t.id == ticketId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Impossible de refuser la mission';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Fermer le ticket après paiement (Client)
  Future<bool> closeTicket(int ticketId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedTicket = await _ticketService.closeTicket(ticketId);
       _updateTicketInList(updatedTicket);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erreur lors de la fermeture';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Assigner (Admin)
  Future<bool> assignTicket(int ticketId, int techId) async {
     _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final updatedTicket = await _ticketService.assignTicket(ticketId, techId);
       _updateTicketInList(updatedTicket);
       _isLoading = false;
       notifyListeners();
       return true;
    } catch (e) {
       _error = 'Erreur assignation';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void _updateTicketInList(TicketModel t) {
    final idx = _tickets.indexWhere((element) => element.id == t.id);
    if (idx != -1) {
      _tickets[idx] = t;
    }
  }

  void _sortTickets() {
     _tickets.sort((a, b) {
        if (a.createdAt == null) return 1;
        if (b.createdAt == null) return -1;
        return DateTime.parse(b.createdAt!).compareTo(DateTime.parse(a.createdAt!));
     });
  }

  // ── OFFERS (Bidding) ──

  /// Load offers for a specific ticket (polling uses this)
  Future<void> fetchOffers(int ticketId) async {
    try {
      final jsonList = await _ticketService.getOffersForTicket(ticketId);
      _currentOffers = jsonList.map((j) => TicketOfferModel.fromJson(j)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching offers: $e');
    }
  }

  /// Technician submitting an offer
  Future<bool> submitOffer(int ticketId, int technicianId, double price, String message) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final offerMap = {
        'ticketId': ticketId,
        'technicianId': technicianId,
        'price': price,
        'message': message,
      };
      await _ticketService.submitOffer(offerMap);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Impossible de soumettre l\'offre';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Client accepting an offer
  Future<bool> acceptOffer(int offerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _ticketService.acceptOffer(offerId);
      
      // We should probably reload the tickets after accepting
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erreur lors de l\'acceptation de l\'offre';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
