import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/ticket_card.dart';
import 'resolve_ticket_screen.dart';

class AssignedTicketsScreen extends StatefulWidget {
  const AssignedTicketsScreen({super.key});

  @override
  State<AssignedTicketsScreen> createState() => _AssignedTicketsScreenState();
}

class _AssignedTicketsScreenState extends State<AssignedTicketsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().user;
      if (user != null && user.id != null) {
        context.read<TicketProvider>().loadTechnicianTickets(user.id!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ticketProvider = context.watch<TicketProvider>();
    final tickets = ticketProvider.filteredTickets; // Filtre potentiellement actif

    return Scaffold(
      appBar: AppBar(title: const Text('Toutes mes missions')),
      body: RefreshIndicator(
        onRefresh: () async {
          final user = context.read<AuthProvider>().user;
          if (user != null && user.id != null) {
            await ticketProvider.loadTechnicianTickets(user.id!);
          }
        },
        child: ticketProvider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : tickets.isEmpty
                ? const Center(child: Text('Aucune mission trouvée'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: tickets.length,
                    itemBuilder: (context, index) {
                      final t = tickets[index];
                      return TicketCard(
                        ticket: t,
                        onTap: () {
                           Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ResolveTicketScreen(ticket: t),
                            ),
                          ).then((_) {
                             final u = context.read<AuthProvider>().user;
                             if (u != null) ticketProvider.loadTechnicianTickets(u.id!);
                          });
                        },
                      );
                    },
                  ),
      ),
    );
  }
}
