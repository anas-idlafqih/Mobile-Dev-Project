import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../data/models/dashboard_stats_model.dart';
import '../../data/services/dashboard_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final DashboardService _dashboardService = DashboardService();
  DashboardStatsModel? _stats;
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final stats = await _dashboardService.getDashboardStats();
      if (mounted) {
        setState(() {
          _stats = stats;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Impossible de charger les statistiques.\nVérifiez votre connexion au serveur.';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Dashboard Administrateur'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStats,
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? Center(child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.error, size: 48),
                      const SizedBox(height: 16),
                      Text(_error, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.error)),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: _loadStats, child: const Text('Réessayer'))
                    ],
                  ),
                ))
              : _stats == null
                  ? const Center(child: Text('Aucune donnée disponible'))
                  : RefreshIndicator(
                      onRefresh: _loadStats,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Vue Globale', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 16),
                            _buildGlobalMetricsCard(),
                            const SizedBox(height: 24),

                            Text('Statistiques Financières', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 16),
                            _buildRevenueCard(),
                            const SizedBox(height: 24),

                            Text('Performances & Évaluations', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 16),
                            _buildPerformanceMetrics(),
                            const SizedBox(height: 24),

                            Text('Répartition des Tickets', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 16),
                            _buildStatusChart(),
                            const SizedBox(height: 24),

                            if (_stats!.priorityStats.isNotEmpty) ...[
                              Text('Priorités', style: Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 16),
                              _buildPriorityChart(),
                              const SizedBox(height: 24),
                            ]
                          ],
                        ),
                      ),
                    ),
    );
  }

  Widget _buildGlobalMetricsCard() {
    return Row(
      children: [
        Expanded(child: _StatCard(icon: Icons.people, title: 'Clients', value: _stats!.totalClients.toString(), color: AppColors.primary)),
        const SizedBox(width: 12),
        Expanded(child: _StatCard(icon: Icons.engineering, title: 'Techniciens', value: _stats!.totalProviders.toString(), color: AppColors.secondary)),
      ],
    );
  }

  Widget _buildRevenueCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
        gradient: AppColors.primaryGradient,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Revenus Totaux Générés', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            DateFormatter.formatMAD(_stats!.totalRevenue),
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSmallStat('Tickets', _stats!.totalTickets.toString()),
              _buildSmallStat('Clôturés', _stats!.closedTickets.toString()),
              _buildSmallStat('Ouverts', _stats!.openTickets.toString()),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSmallStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildPerformanceMetrics() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                const Icon(Icons.star, color: AppColors.golden, size: 32),
                const SizedBox(height: 8),
                Text(_stats!.averageProviderRating.toStringAsFixed(1), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const Text('Note Techniciens', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
            Container(width: 1, height: 50, color: AppColors.divider),
            Column(
              children: [
                const Icon(Icons.timer, color: AppColors.primary, size: 32),
                const SizedBox(height: 8),
                Text('${_stats!.averageTicketResolutionTime.toStringAsFixed(1)} h', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const Text('Résolution Moyenne', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChart() {
    int total = _stats!.totalTickets;
    if (total == 0) return const Card(child: Padding(padding: EdgeInsets.all(20), child: Center(child: Text('Peu de données'))));

    final resolved = _stats!.resolvedTickets + _stats!.closedTickets; // Regroupe
    final inProgress = _stats!.inProgressTickets;
    final open = _stats!.openTickets;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: [
                PieChartSectionData(color: AppColors.error, value: open.toDouble(), title: '$open', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                PieChartSectionData(color: AppColors.primary, value: inProgress.toDouble(), title: '$inProgress', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                PieChartSectionData(color: AppColors.secondary, value: resolved.toDouble(), title: '$resolved', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: _stats!.priorityStats.map((e) => e.count).reduce((a, b) => a > b ? a : b).toDouble() * 1.2,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      if (value.toInt() >= 0 && value.toInt() < _stats!.priorityStats.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(_stats!.priorityStats[value.toInt()].priority, style: const TextStyle(fontSize: 10)),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(_stats!.priorityStats.length, (index) {
                final stat = _stats!.priorityStats[index];
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: stat.count.toDouble(),
                      color: AppColors.getPriorityColor(stat.priority),
                      width: 20,
                      borderRadius: BorderRadius.circular(4),
                    )
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({required this.icon, required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 16),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
