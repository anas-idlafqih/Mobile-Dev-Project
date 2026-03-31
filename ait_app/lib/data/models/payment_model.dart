/// Modèle pour les paiements
class PaymentModel {
  final int? id;
  final int userId;
  final int ticketId;
  final double amount;
  final String currency; // "MAD"
  final String status; // PENDING | COMPLETED | CANCELLED
  final String? paymentMethod;
  final String? transactionId;
  final String? createdAt;

  const PaymentModel({
    this.id,
    required this.userId,
    required this.ticketId,
    required this.amount,
    this.currency = 'MAD',
    required this.status,
    this.paymentMethod,
    this.transactionId,
    this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as int?,
      userId: json['userId'] as int? ?? 0,
      ticketId: json['ticketId'] as int? ?? 0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'MAD',
      status: json['status'] as String? ?? 'PENDING',
      paymentMethod: json['paymentMethod'] as String?,
      transactionId: json['transactionId'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'ticketId': ticketId,
      'amount': amount,
      'currency': currency,
      'status': status,
      if (paymentMethod != null) 'paymentMethod': paymentMethod,
      if (transactionId != null) 'transactionId': transactionId,
    };
  }
}
