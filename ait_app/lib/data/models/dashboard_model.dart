class DashboardStatsModel {
  final int totalUsers;
  final int totalClients;
  final int totalProviders;
  final int totalTickets;
  final int openTickets;
  final int resolvedTickets;
  final int closedTickets;
  final double totalRevenue;
  final double? averageTicketResolutionTime;
  final double? averageProviderRating;
  final double? averageClientSatisfaction;
  final List<TicketCategoryStatsModel> categoryStats;
  final List<PriorityStatsModel> priorityStats;

  DashboardStatsModel({
    required this.totalUsers,
    required this.totalClients,
    required this.totalProviders,
    required this.totalTickets,
    required this.openTickets,
    required this.resolvedTickets,
    required this.closedTickets,
    required this.totalRevenue,
    this.averageTicketResolutionTime,
    this.averageProviderRating,
    this.averageClientSatisfaction,
    required this.categoryStats,
    required this.priorityStats,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      totalUsers: json['totalUsers'] as int? ?? 0,
      totalClients: json['totalClients'] as int? ?? 0,
      totalProviders: json['totalProviders'] as int? ?? 0,
      totalTickets: json['totalTickets'] as int? ?? 0,
      openTickets: json['openTickets'] as int? ?? 0,
      resolvedTickets: json['resolvedTickets'] as int? ?? 0,
      closedTickets: json['closedTickets'] as int? ?? 0,
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble() ?? 0.0,
      averageTicketResolutionTime: (json['averageTicketResolutionTime'] as num?)?.toDouble(),
      averageProviderRating: (json['averageProviderRating'] as num?)?.toDouble(),
      averageClientSatisfaction: (json['averageClientSatisfaction'] as num?)?.toDouble(),
      categoryStats: (json['categoryStats'] as List<dynamic>?)
              ?.map((e) => TicketCategoryStatsModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      priorityStats: (json['priorityStats'] as List<dynamic>?)
              ?.map((e) => PriorityStatsModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class TicketCategoryStatsModel {
  final String category;
  final int count;
  final int resolved;
  final int pending;

  TicketCategoryStatsModel({
    required this.category,
    required this.count,
    required this.resolved,
    required this.pending,
  });

  factory TicketCategoryStatsModel.fromJson(Map<String, dynamic> json) {
    return TicketCategoryStatsModel(
      category: json['category'] as String? ?? 'N/A',
      count: json['count'] as int? ?? 0,
      resolved: json['resolved'] as int? ?? 0,
      pending: json['pending'] as int? ?? 0,
    );
  }
}

class PriorityStatsModel {
  final String priority;
  final int count;

  PriorityStatsModel({
    required this.priority,
    required this.count,
  });

  factory PriorityStatsModel.fromJson(Map<String, dynamic> json) {
    return PriorityStatsModel(
      priority: json['priority'] as String? ?? 'N/A',
      count: json['count'] as int? ?? 0,
    );
  }
}
