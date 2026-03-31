import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/ticket_provider.dart';
import '../../data/services/provider_service.dart';
import '../../data/models/user_model.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/ticket_card.dart';

class AdminTicketsScreen extends StatefulWidget {
  const AdminTicketsScreen({super.key});

  @override
  State<AdminTicketsScreen> createState() => _AdminTicketsScreenState();
}

class _AdminTicketsScreenState extends State<AdminTicketsScreen> {
  final ProviderService _providerService = ProviderService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TicketProvider>().loadAllTickets();
    });
  }

  void _showAssignDialog(int ticketId) async {
    // 1. Récupérer les techniciens dispos
    final providers = await _providerService.getAvailableProviders();

    if (!mounted) return;

    if (providers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucun technicien disponible')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Assigner un Technicien', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: providers.length,
                  itemBuilder: (context, index) {
                    final p = providers[index];
                    return ListTile(
                      leading: CircleAvatar(child: Text(p.initials)),
                      title: Text(p.fullName),
                      subtitle: Text('${p.city} - Note: ${p.averageRating}⭐'),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
                        onPressed: () async {
                           Navigator.pop(context);
                           final success = await context.read<TicketProvider>().assignTicket(ticketId, p.id!);
                           if (success && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Ticket assigné avec succès'), backgroundColor: AppColors.secondary),
                              );
                           }
                        },
                        child: const Text('Assigner'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticketProvider = context.watch<TicketProvider>();
    // Important: L'admin peut voir tous les tickets
    // ticketProvider.filteredTickets utilise un flag pour s'abonner
    final tickets = ticketProvider.filteredTickets;
    
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des Tickets')),
      body: Column(
        children: [
          // Row of filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildFilterChip('ALL', 'Tous'),
                _buildFilterChip('OPEN', 'À Assigner (Open)'),
                _buildFilterChip('IN_PROGRESS', 'En cours'),
                _buildFilterChip('RESOLVED', 'Résolus'),
              ],
            ),
          ),
          Expanded(
             child: ticketProvider.isLoading
                 ? const Center(child: CircularProgressIndicator())
                 : tickets.isEmpty
                     ? const Center(child: Text('Aucun ticket correspondant'))
                     : ListView.builder(
                         padding: const EdgeInsets.all(16),
                         itemCount: tickets.length,
                         itemBuilder: (context, index) {
                            final t = tickets[index];
                            return Stack(
                              children: [
                                TicketCard(
                                  ticket: t,
                                  onTap: () {
                                    // Détail admin si on veut (ici on ouvre le dialog si OPEN directement sur un bouton superposé)
                                  },
                                ),
                                if (t.status == 'OPEN')
                                  Positioned(
                                    right: 16,
                                    bottom: 24,
                                    child: ElevatedButton.icon(
                                      onPressed: () => _showAssignDialog(t.id!),
                                      icon: const Icon(Icons.person_add, size: 16),
                                      label: const Text('Assigner'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.accent,
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                         },
                       ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String filterValue, String label) {
    final ticketProvider = context.watch<TicketProvider>();
    final isSelected = ticketProvider.currentFilter == filterValue;

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            ticketProvider.setFilter(filterValue);
          }
        },
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textPrimary,
        ),
      ),
    );
  }
}
