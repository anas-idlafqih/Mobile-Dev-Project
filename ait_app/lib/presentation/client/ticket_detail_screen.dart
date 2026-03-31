import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../data/models/ticket_model.dart';
import '../../data/services/ticket_service.dart';
import '../../data/services/payment_service.dart';
import '../../data/models/payment_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../widgets/custom_button.dart';
import '../widgets/status_badge.dart';
import '../widgets/priority_chip.dart';
import '../widgets/payment_bottom_sheet.dart';
import '../widgets/rating_dialog.dart';
import '../../data/services/rating_service.dart';

class TicketDetailScreen extends StatefulWidget {
  final int ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final TicketService _ticketService = TicketService();
  final PaymentService _paymentService = PaymentService();
  final RatingService _ratingService = RatingService();
  
  TicketModel? _ticket;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTicket();
  }

  Future<void> _loadTicket() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final ticket = await _ticketService.getTicketById(widget.ticketId);
      setState(() {
        _ticket = ticket;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Impossible de charger le ticket.';
        _isLoading = false;
      });
    }
  }

  void _handlePay() async {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null || _ticket == null) return;

    final amountToPay = _ticket!.finalPrice ?? _ticket!.estimatedPrice;

    if (amountToPay == null || amountToPay <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de procéder au paiement : Aucun prix défini.'), backgroundColor: AppColors.error),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PaymentBottomSheet(
        amount: amountToPay,
        onPaymentSuccess: () async {
          Navigator.pop(context); // Close BottomSheet
          setState(() => _isLoading = true);
          
          try {
            // 1. Enregistrer le paiement en bdd
            final newPayment = PaymentModel(
              userId: userId,
              ticketId: _ticket!.id!,
              amount: amountToPay,
              status: 'COMPLETED',
              paymentMethod: 'CREDIT_CARD',
            );
            await _paymentService.createPayment(newPayment);

            // 2. Mettre le ticket à CLOSED
            await context.read<TicketProvider>().closeTicket(_ticket!.id!);
            
            if (mounted) {
               ScaffoldMessenger.of(context).showSnackBar(
                 const SnackBar(content: Text('Paiement réussi. Le ticket est maintenant fermé !'), backgroundColor: AppColors.secondary),
               );
               _loadTicket(); // Recharger UI
               
               // Optionnel: Proposer immédiatement de noter le technicien
               _handleRate();
            }
          } catch (e) {
             if (mounted) {
               ScaffoldMessenger.of(context).showSnackBar(
                 const SnackBar(content: Text('Erreur inattendue après le paiement'), backgroundColor: AppColors.error),
               );
               setState(() => _isLoading = false);
             }
          }
        },
      ),
    );
  }

  void _handleRate() {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null || _ticket == null || _ticket!.assignedTechnicianId == null) return;

    showDialog(
      context: context,
      builder: (context) => RatingDialog(
        clientId: userId,
        providerId: _ticket!.assignedTechnicianId!,
        providerName: _ticket!.technicianName ?? 'le technicien',
        onSubmit: (rating, comment) async {
          try {
            await _ratingService.rateProvider(
              clientId: userId,
              providerId: _ticket!.assignedTechnicianId!,
              rating: rating,
              comment: comment,
            );
            return Future.value(); // success
          } catch (e) {
            throw Exception('Erreur');
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null || _ticket == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détails')),
        body: Center(child: Text(_error ?? 'Erreur')),
      );
    }

    final ticket = _ticket!;
    final isResolved = ticket.status == 'RESOLVED';
    final isClosed = ticket.status == 'CLOSED';

    return Scaffold(
      appBar: AppBar(
        title: Text('Ticket #${ticket.ticketNumber ?? ticket.id}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête (Statut & Prix)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusBadge(status: ticket.status),
                if (ticket.finalPrice != null)
                   Text(
                     DateFormatter.formatMAD(ticket.finalPrice),
                     style: Theme.of(context).textTheme.titleLarge?.copyWith(
                           color: AppColors.primary,
                           fontWeight: FontWeight.bold,
                         ),
                   )
                else if (ticket.estimatedPrice != null)
                   Text(
                     '~${DateFormatter.formatMAD(ticket.estimatedPrice)}',
                     style: Theme.of(context).textTheme.titleMedium?.copyWith(
                           color: AppColors.textSecondary,
                         ),
                   ),
              ],
            ),
            const SizedBox(height: 16),

            // Titre
            Text(ticket.title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            
            // Infos clés
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PriorityChip(priority: ticket.priority),
                if (ticket.category != null)
                  Chip(
                    label: Text(ticket.category!),
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                  ),
              ],
            ),
            const SizedBox(height: 24),

            // Description Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.description_outlined, size: 20, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(ticket.description, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Section Résolution (si applicable)
            if (ticket.resolution != null && ticket.resolution!.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.check_circle_outline, size: 20, color: AppColors.secondary),
                        SizedBox(width: 8),
                        Text('Solution Apportée', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.secondary)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(ticket.resolution!, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            
            const SizedBox(height: 24),
            
            // Infos complémentaires
            Row(
              children: [
                const Icon(Icons.person_outline, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text('Technicien : ${ticket.technicianName ?? "Non assigné"}', style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text('Créé le : ${DateFormatter.formatDateTime(DateFormatter.parseDate(ticket.createdAt))}', style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),

            const SizedBox(height: 48),

            // Actions client
            if (isResolved)
              Column(
                children: [
                  CustomButton(
                    text: AppStrings.pay,
                    onPressed: _handlePay,
                    icon: Icons.payment,
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    text: AppStrings.rate,
                    onPressed: _handleRate,
                    isOutlined: true,
                    icon: Icons.star_border,
                  ),
                ],
              ),
            
            if (isClosed)
              CustomButton(
                 text: AppStrings.rate,
                 onPressed: _handleRate,
                 isOutlined: true,
                 icon: Icons.star_border,
              ),

          ],
        ),
      ),
    );
  }
}
