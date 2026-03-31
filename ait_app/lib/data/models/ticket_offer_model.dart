class TicketOfferModel {
  final int? id;
  final int ticketId;
  final int technicianId;
  final double price;
  final String? message;
  final String status;
  final String? createdAt;
  final String? technicianName;
  final double? technicianRating;

  const TicketOfferModel({
    this.id,
    required this.ticketId,
    required this.technicianId,
    required this.price,
    this.message,
    this.status = 'PENDING',
    this.createdAt,
    this.technicianName,
    this.technicianRating,
  });

  factory TicketOfferModel.fromJson(Map<String, dynamic> json) {
    return TicketOfferModel(
      id: json['id'] as int?,
      ticketId: (json['ticketId'] as num).toInt(),
      technicianId: (json['technicianId'] as num).toInt(),
      price: (json['price'] as num).toDouble(),
      message: json['message'] as String?,
      status: json['status'] as String? ?? 'PENDING',
      createdAt: json['createdAt'] as String?,
      technicianName: json['technicianName'] as String?,
      technicianRating: (json['technicianRating'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'ticketId': ticketId,
      'technicianId': technicianId,
      'price': price,
      if (message != null) 'message': message,
      'status': status,
    };
  }
}
