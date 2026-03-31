import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../widgets/ticket_card.dart';
import 'ticket_detail_screen.dart';

/// Onglet Mes Tickets (sous ClientHomeScreen)
class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().user;
      if (user != null && user.id != null) {
        context.read<TicketProvider>().loadClientTickets(user.id!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ticketProvider = context.watch<TicketProvider>();
    final tickets = ticketProvider.filteredTickets;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.myTickets),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filtres horizontaux
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildFilterChip('ALL', 'Tous'),
                _buildFilterChip('OPEN', AppStrings.open),
                _buildFilterChip('IN_PROGRESS', AppStrings.inProgress),
                _buildFilterChip('RESOLVED', AppStrings.resolved),
                _buildFilterChip('CLOSED', AppStrings.closed),
              ],
            ),
          ),
          
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                final user = context.read<AuthProvider>().user;
                if (user != null && user.id != null) {
                  await context.read<TicketProvider>().loadClientTickets(user.id!);
                }
              },
              child: ticketProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : tickets.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.assignment_outlined, size: 60, color: AppColors.textSecondary.withOpacity(0.5)),
                              const SizedBox(height: 16),
                              Text(AppStrings.noTickets, style: TextStyle(color: AppColors.textSecondary)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: tickets.length,
                          itemBuilder: (context, index) {
                            final ticket = tickets[index];
                            return TicketCard(
                              ticket: ticket,
                              showTechnician: true,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TicketDetailScreen(ticketId: ticket.id!),
                                  ),
                                );
                              },
                            );
                          },
                        ),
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
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
