/// Modèle notification utilisateur
class NotificationModel {
  final int? id;
  final int? userId;
  final String title;
  final String message;
  final bool isRead;
  final String? type;
  final String? createdAt;

  const NotificationModel({
    this.id,
    this.userId,
    required this.title,
    required this.message,
    this.isRead = false,
    this.type,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as int?,
      userId: json['userId'] as int?,
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      isRead: json['isRead'] as bool? ?? false,
      type: json['type'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (userId != null) 'userId': userId,
      'title': title,
      'message': message,
      'isRead': isRead,
      if (type != null) 'type': type,
    };
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      userId: userId,
      title: title,
      message: message,
      isRead: isRead ?? this.isRead,
      type: type,
      createdAt: createdAt,
    );
  }
}
