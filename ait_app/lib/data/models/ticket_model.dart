/// Modèle ticket d'assistance informatique
class TicketModel {
  final int? id;
  final String? ticketNumber;
  final int? clientId;
  final int? assignedTechnicianId;
  final String title;
  final String description;
  final String status; // OPEN | IN_PROGRESS | RESOLVED | CLOSED
  final String priority; // LOW | MEDIUM | HIGH | CRITICAL
  final String? severity;
  final String? category;
  final String? subcategory;
  final String? location;
  final double? estimatedPrice;
  final double? finalPrice;
  final String requestMode; // DIRECT | BIDDING
  final String currency;
  final String? dueDate;
  final String? resolvedAt;
  final String? resolution;
  final String? createdAt;
  final String? technicianName; // Champ calculé optionnel

  const TicketModel({
    this.id,
    this.ticketNumber,
    this.clientId,
    this.assignedTechnicianId,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    this.severity,
    this.category,
    this.subcategory,
    this.location,
    this.estimatedPrice,
    this.finalPrice,
    this.requestMode = 'DIRECT',
    this.currency = 'MAD',
    this.dueDate,
    this.resolvedAt,
    this.resolution,
    this.createdAt,
    this.technicianName,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['id'] as int?,
      ticketNumber: json['ticketNumber'] as String?,
      clientId: json['clientId'] as int?,
      assignedTechnicianId: json['assignedTechnicianId'] as int?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'OPEN',
      priority: json['priority'] as String? ?? 'MEDIUM',
      severity: json['severity'] as String?,
      category: json['category'] as String?,
      subcategory: json['subcategory'] as String?,
      location: json['location'] as String?,
      estimatedPrice: (json['estimatedPrice'] as num?)?.toDouble(),
      finalPrice: (json['finalPrice'] as num?)?.toDouble(),
      requestMode: json['requestMode'] as String? ?? 'DIRECT',
      currency: json['currency'] as String? ?? 'MAD',
      dueDate: json['dueDate'] as String?,
      resolvedAt: json['resolvedAt'] as String?,
      resolution: json['resolution'] as String?,
      createdAt: json['createdAt'] as String?,
      technicianName: json['technicianName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (clientId != null) 'clientId': clientId,
      if (assignedTechnicianId != null) 'assignedTechnicianId': assignedTechnicianId,
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      if (severity != null) 'severity': severity,
      if (category != null) 'category': category,
      if (subcategory != null) 'subcategory': subcategory,
      if (location != null) 'location': location,
      if (estimatedPrice != null) 'estimatedPrice': estimatedPrice,
      if (finalPrice != null) 'finalPrice': finalPrice,
      'requestMode': requestMode,
      'currency': currency,
    };
  }

  /// Libellé du statut en français
  String get statusLabel {
    switch (status) {
      case 'OPEN':
        return 'Ouvert';
      case 'PENDING_ACCEPTANCE':
        return 'En attente tech';
      case 'OPEN_FOR_BIDS':
        return 'En attente d\'offres';
      case 'ASSIGNED':
        return 'Assigné';
      case 'IN_PROGRESS':
        return 'En cours';
      case 'RESOLVED':
        return 'En att. paiement';
      case 'CLOSED':
        return 'Payé';
      default:
        return status;
    }
  }

  /// Libellé de la priorité en français
  String get priorityLabel {
    switch (priority) {
      case 'LOW':
        return 'Faible';
      case 'MEDIUM':
        return 'Moyen';
      case 'HIGH':
        return 'Élevé';
      case 'CRITICAL':
        return 'Critique';
      default:
        return priority;
    }
  }

  bool get isOpen => status == 'OPEN';
  bool get isPendingAcceptance => status == 'PENDING_ACCEPTANCE';
  bool get isOpenForBids => status == 'OPEN_FOR_BIDS';
  bool get isAssigned => status == 'ASSIGNED';
  bool get isInProgress => status == 'IN_PROGRESS';
  bool get isResolved => status == 'RESOLVED';
  bool get isClosed => status == 'CLOSED';
  bool get hasPrice => finalPrice != null || estimatedPrice != null;
  bool get isBiddingMode => requestMode == 'BIDDING';

  TicketModel copyWith({
    int? id,
    String? ticketNumber,
    int? clientId,
    int? assignedTechnicianId,
    String? title,
    String? description,
    String? status,
    String? priority,
    String? severity,
    String? category,
    String? subcategory,
    String? location,
    double? estimatedPrice,
    double? finalPrice,
    String? requestMode,
    String? currency,
    String? createdAt,
    String? resolvedAt,
    String? resolution,
    String? technicianName,
  }) {
    return TicketModel(
      id: id ?? this.id,
      ticketNumber: ticketNumber ?? this.ticketNumber,
      clientId: clientId ?? this.clientId,
      assignedTechnicianId: assignedTechnicianId ?? this.assignedTechnicianId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      severity: severity ?? this.severity,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      location: location ?? this.location,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      finalPrice: finalPrice ?? this.finalPrice,
      requestMode: requestMode ?? this.requestMode,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      resolution: resolution ?? this.resolution,
      technicianName: technicianName ?? this.technicianName,
    );
  }
}
