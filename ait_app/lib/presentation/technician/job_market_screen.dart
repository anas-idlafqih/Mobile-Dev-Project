import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/models/ticket_model.dart';
import '../../data/services/ticket_service.dart';
import '../../core/constants/app_colors.dart';
import 'submit_offer_screen.dart';

class JobMarketScreen extends StatefulWidget {
  const JobMarketScreen({super.key});

  @override
  State<JobMarketScreen> createState() => _JobMarketScreenState();
}

class _JobMarketScreenState extends State<JobMarketScreen> {
  final TicketService _ticketService = TicketService();
  
  List<TicketModel> _openBids = [];
  bool _isLoading = true;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _fetchOpenBids();
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _fetchOpenBids(quiet: true);
    });
  }

  Future<void> _fetchOpenBids({bool quiet = false}) async {
    if (!quiet) setState(() => _isLoading = true);
    try {
      final tickets = await _ticketService.getTicketsByStatus('OPEN_FOR_BIDS');
      if (mounted) {
        setState(() {
          _openBids = tickets.where((t) => t.isBiddingMode).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marché de l\'Assistance'),
        centerTitle: true,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: () => _fetchOpenBids(),
            child: _openBids.isEmpty
              ? ListView( // Envelopper dans listView pour que le refresh indicator marche quand c'est vide
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                    const Center(
                      child: Text(
                        'Aucune demande en attente.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _openBids.length,
                  itemBuilder: (context, index) {
                    final ticket = _openBids[index];
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.primaryLight,
                          child: Icon(Icons.build, color: AppColors.primary),
                        ),
                        title: Text(ticket.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Text(ticket.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.location_on, size: 14, color: AppColors.secondary),
                                const SizedBox(width: 4),
                                Expanded(child: Text(ticket.location ?? 'Non précisé', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
                              ],
                            ),
                          ],
                        ),
                        trailing: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SubmitOfferScreen(ticket: ticket),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Voir'),
                        ),
                      ),
                    );
                  },
                ),
          ),
    );
  }
}
