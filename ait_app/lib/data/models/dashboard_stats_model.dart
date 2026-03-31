/// Modèle pour les statistiques du Dashboard (Admin)
class DashboardStatsModel {
  final int totalTickets;
  final int openTickets;
  final int inProgressTickets;
  final int resolvedTickets;
  final int closedTickets;
  final double totalRevenue;
  final int totalClients;
  final int totalProviders;
  final double averageTicketResolutionTime;
  final double averageProviderRating;
  final double averageClientSatisfaction;
  final List<TicketCategoryStatsModel> categoryStats;
  final List<PriorityStatsModel> priorityStats;

  const DashboardStatsModel({
    this.totalTickets = 0,
    this.openTickets = 0,
    this.inProgressTickets = 0,
    this.resolvedTickets = 0,
    this.closedTickets = 0,
    this.totalRevenue = 0.0,
    this.totalClients = 0,
    this.totalProviders = 0,
    this.averageTicketResolutionTime = 0.0,
    this.averageProviderRating = 0.0,
    this.averageClientSatisfaction = 0.0,
    this.categoryStats = const [],
    this.priorityStats = const [],
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      totalTickets: json['totalTickets'] as int? ?? 0,
      openTickets: json['openTickets'] as int? ?? 0,
      inProgressTickets: json['inProgressTickets'] as int? ?? 0,
      resolvedTickets: json['resolvedTickets'] as int? ?? 0,
      closedTickets: json['closedTickets'] as int? ?? 0,
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble() ?? 0.0,
      totalClients: json['totalClients'] as int? ?? 0,
      totalProviders: json['totalProviders'] as int? ?? 0,
      averageTicketResolutionTime: (json['averageTicketResolutionTime'] as num?)?.toDouble() ?? 0.0,
      averageProviderRating: (json['averageProviderRating'] as num?)?.toDouble() ?? 0.0,
      averageClientSatisfaction: (json['averageClientSatisfaction'] as num?)?.toDouble() ?? 0.0,
      categoryStats: (json['categoryStats'] as List<dynamic>?)
              ?.map((e) => TicketCategoryStatsModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      priorityStats: (json['priorityStats'] as List<dynamic>?)
              ?.map((e) => PriorityStatsModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

class TicketCategoryStatsModel {
  final String category;
  final int count;
  final int resolved;
  final int pending;

  const TicketCategoryStatsModel({
    required this.category,
    required this.count,
    required this.resolved,
    required this.pending,
  });

  factory TicketCategoryStatsModel.fromJson(Map<String, dynamic> json) {
    return TicketCategoryStatsModel(
      category: json['category'] ?? 'Inconnu',
      count: json['count'] as int? ?? 0,
      resolved: json['resolved'] as int? ?? 0,
      pending: json['pending'] as int? ?? 0,
    );
  }
}

class PriorityStatsModel {
  final String priority;
  final int count;

  const PriorityStatsModel({
    required this.priority,
    required this.count,
  });

  factory PriorityStatsModel.fromJson(Map<String, dynamic> json) {
    return PriorityStatsModel(
      priority: json['priority'] ?? 'Inconnu',
      count: json['count'] as int? ?? 0,
    );
  }
}
