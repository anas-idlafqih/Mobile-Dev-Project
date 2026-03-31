import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../data/services/rating_service.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/ticket_card.dart';
import 'resolve_ticket_screen.dart';

class TechnicianDashboardTab extends StatefulWidget {
  const TechnicianDashboardTab({super.key});

  @override
  State<TechnicianDashboardTab> createState() => _TechnicianDashboardTabState();
}

class _TechnicianDashboardTabState extends State<TechnicianDashboardTab> {
  final RatingService _ratingService = RatingService();
  
  bool _isAvailable = false;
  double _rating = 0.0;
  bool _isLoadingRating = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final user = context.read<AuthProvider>().user;
    if (user != null && user.id != null) {
      if (mounted) setState(() => _isAvailable = user.isAvailable ?? false);
      
      try {
        final rating = await _ratingService.getProviderAverageRating(user.id!);
        if (mounted) {
           setState(() {
             _rating = rating;
             _isLoadingRating = false;
           });
        }
      } catch (e) {
        if (mounted) setState(() => _isLoadingRating = false);
      }
    }
  }

  void _toggleAvailability(bool newValue) async {
    // Mise à jour optimiste
    setState(() => _isAvailable = newValue);

    final success = await context.read<AuthProvider>().toggleAvailability(newValue);
    if (!success) {
      // Rollback
      setState(() => _isAvailable = !newValue);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.read<AuthProvider>().error ?? 'Erreur maj disponibilité')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final ticketProvider = context.watch<TicketProvider>();
    
    // Statistiques rapides
    final tickets = ticketProvider.tickets;
    final activeCount = tickets.where((t) => t.status == 'IN_PROGRESS').length;
    final completedCount = tickets.where((t) => t.status == 'RESOLVED' || t.status == 'CLOSED').length;
    
    // Seulement les 3 derniers 'IN_PROGRESS' ou 'OPEN' assignés
    final currentMissions = tickets.where((t) => t.status != 'CLOSED' && t.status != 'RESOLVED').take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Technicien ${user?.fullName.split(' ')[0] ?? ''}'),
        actions: [
          Row(
            children: [
              Text(
                _isAvailable ? 'En ligne' : 'Hors ligne',
                style: TextStyle(
                  color: _isAvailable ? AppColors.secondary : Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Switch(
                value: _isAvailable,
                onChanged: _toggleAvailability,
                activeColor: AppColors.secondary,
                inactiveThumbColor: Colors.white70,
                inactiveTrackColor: Colors.white24,
              ),
            ],
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadData();
          if (user != null) await ticketProvider.loadTechnicianTickets(user.id!);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats Grid
              Row(
                children: [
                  Expanded(
                    child: _buildStatBox(
                       'Actives', 
                       activeCount.toString(), 
                       Icons.build_circle, 
                       AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatBox(
                       'Complétées', 
                       completedCount.toString(), 
                       Icons.check_circle, 
                       AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatBox(
                       'Note', 
                       _isLoadingRating ? '...' : _rating.toStringAsFixed(1), 
                       Icons.star, 
                       AppColors.golden,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Liste missions
              Text('Missions en cours', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),

              if (ticketProvider.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (currentMissions.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.coffee, size: 48, color: AppColors.textSecondary.withOpacity(0.5)),
                      const SizedBox(height: 16),
                      Text('Aucune mission en cours', style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                )
              else
                 ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: currentMissions.length,
                  itemBuilder: (context, index) {
                    final t = currentMissions[index];
                    return TicketCard(
                      ticket: t,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ResolveTicketScreen(ticket: t),
                          ),
                        ).then((_) {
                           if (user != null) ticketProvider.loadTechnicianTickets(user.id!);
                        });
                      },
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatBox(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
             color: color.withOpacity(0.1),
             blurRadius: 10,
             offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
