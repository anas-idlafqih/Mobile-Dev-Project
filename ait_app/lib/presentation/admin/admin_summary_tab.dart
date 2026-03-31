import 'package:flutter/material.dart';
import '../../data/services/dashboard_service.dart';
import '../../data/models/dashboard_stats_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../widgets/stat_card.dart';
import '../shared/profile_screen.dart'; // Pour aller au profil admin / deconnexion

class AdminSummaryTab extends StatefulWidget {
  const AdminSummaryTab({super.key});

  @override
  State<AdminSummaryTab> createState() => _AdminSummaryTabState();
}

class _AdminSummaryTabState extends State<AdminSummaryTab> {
  final DashboardService _dashboardService = DashboardService();
  DashboardStatsModel? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    try {
      final stats = await _dashboardService.getDashboardStats();
      if (mounted) {
        setState(() {
          _stats = stats;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
               Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: _isLoading 
              ? const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
              : _stats == null
                  ? const Center(child: Text('Erreur de chargement des statistiques'))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Vue Générale', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 16),
                        
                        // Grille de statistiques
                        GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          shrinkWrap: true,
                          childAspectRatio: 1.3,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            StatCard(
                              title: 'Tickets Totaux',
                              value: _stats!.totalTickets.toString(),
                              icon: Icons.confirmation_number,
                              color: AppColors.primary,
                            ),
                            StatCard(
                              title: 'À Assigner (Ouverts)',
                              value: _stats!.openTickets.toString(),
                              icon: Icons.assignment_late,
                              color: AppColors.statusOpen,
                            ),
                            StatCard(
                              title: 'Revenus (CA)',
                              value: DateFormatter.formatMAD(_stats!.totalRevenue),
                              icon: Icons.attach_money,
                              color: AppColors.golden,
                            ),
                            StatCard(
                              title: 'Techniciens',
                              value: _stats!.totalProviders.toString(),
                              icon: Icons.engineering,
                              color: AppColors.secondary,
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 32),
                        Text('Répartition Utilisateurs', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 16),
                        
                        Row(
                          children: [
                            Expanded(
                              child: _buildUserBox('Clients', _stats!.totalClients, Icons.person, AppColors.textPrimary),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildUserBox('Techniciens', _stats!.totalProviders, Icons.handyman, AppColors.textPrimary),
                            ),
                          ],
                        ),
                      ],
                    ),
        ),
      ),
    );
  }

  Widget _buildUserBox(String title, int count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(count.toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(title, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          )
        ],
      ),
    );
  }
}
