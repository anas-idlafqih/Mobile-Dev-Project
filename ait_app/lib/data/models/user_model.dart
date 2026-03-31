/// Modèle utilisateur — CLIENT, TECHNICIEN, ADMIN
class UserModel {
  final int? id;
  final String username;
  final String email;
  final String? password;
  final String fullName;
  final String? phone;
  final String role; // CLIENT | TECHNICIEN | ADMIN
  final String? specialization;
  final int? yearsOfExperience;
  final double? hourlyRate;
  final bool? isAvailable;
  final String? address;
  final String? city;
  final String? postalCode;
  final double? averageRating;
  final int? totalReviews;
  final bool? isActive;
  final String? createdAt;

  const UserModel({
    this.id,
    required this.username,
    required this.email,
    this.password,
    required this.fullName,
    this.phone,
    required this.role,
    this.specialization,
    this.yearsOfExperience,
    this.hourlyRate,
    this.isAvailable,
    this.address,
    this.city,
    this.postalCode,
    this.averageRating,
    this.totalReviews,
    this.isActive,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?,
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      password: json['password'] as String?,
      fullName: json['fullName'] as String? ?? '',
      phone: json['phone'] as String?,
      role: json['role'] as String? ?? 'CLIENT',
      specialization: json['specialization'] as String?,
      yearsOfExperience: json['yearsOfExperience'] as int?,
      hourlyRate: (json['hourlyRate'] as num?)?.toDouble(),
      isAvailable: json['isAvailable'] as bool?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      postalCode: json['postalCode'] as String?,
      averageRating: (json['averageRating'] as num?)?.toDouble(),
      totalReviews: json['totalReviews'] as int?,
      isActive: json['isActive'] as bool?,
      createdAt: json['createdAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'username': username,
      'email': email,
      if (password != null) 'password': password,
      'fullName': fullName,
      if (phone != null) 'phone': phone,
      'role': role,
      if (specialization != null) 'specialization': specialization,
      if (yearsOfExperience != null) 'yearsOfExperience': yearsOfExperience,
      if (hourlyRate != null) 'hourlyRate': hourlyRate,
      if (isAvailable != null) 'isAvailable': isAvailable,
      if (address != null) 'address': address,
      if (city != null) 'city': city,
      if (postalCode != null) 'postalCode': postalCode,
    };
  }

  /// Initiales pour l'avatar
  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return 'U';
  }

  /// Libellé du rôle en français
  String get roleLabel {
    switch (role) {
      case 'CLIENT':
        return 'Client';
      case 'TECHNICIEN':
        return 'Technicien';
      case 'ADMIN':
        return 'Administrateur';
      default:
        return role;
    }
  }

  UserModel copyWith({
    int? id,
    String? username,
    String? email,
    String? password,
    String? fullName,
    String? phone,
    String? role,
    String? specialization,
    int? yearsOfExperience,
    double? hourlyRate,
    bool? isAvailable,
    String? address,
    String? city,
    String? postalCode,
    double? averageRating,
    int? totalReviews,
    bool? isActive,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      specialization: specialization ?? this.specialization,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      isAvailable: isAvailable ?? this.isAvailable,
      address: address ?? this.address,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
