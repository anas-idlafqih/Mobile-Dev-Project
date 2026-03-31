import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/ticket_model.dart';
import '../../providers/ticket_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../widgets/custom_button.dart';
import '../widgets/status_badge.dart';
import '../widgets/priority_chip.dart';

/// Écran permettant au technicien de détailler et résoudre la mission
class ResolveTicketScreen extends StatefulWidget {
  final TicketModel ticket;

  const ResolveTicketScreen({super.key, required this.ticket});

  @override
  State<ResolveTicketScreen> createState() => _ResolveTicketScreenState();
}

class _ResolveTicketScreenState extends State<ResolveTicketScreen> {
  final _resolutionController = TextEditingController();

  @override
  void dispose() {
    _resolutionController.dispose();
    super.dispose();
  }

  void _handleStartMission() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Démarrer la mission ?'),
        content: const Text('Confirmez-vous le début de l\'intervention ?\nLe client sera notifié.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final success = await context.read<TicketProvider>().startMission(widget.ticket.id!);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mission démarrée ! Bonne intervention.'), backgroundColor: AppColors.primary),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.read<TicketProvider>().error ?? 'Erreur inattendue'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _handleResolve() async {
    if (_resolutionController.text.trim().isEmpty) {
       ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(content: Text('Veuillez décrire la solution apportée'), backgroundColor: AppColors.error),
       );
       return;
    }

    final success = await context.read<TicketProvider>().resolveTicket(
      widget.ticket.id!, 
      _resolutionController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mission résolue avec succès !'), backgroundColor: AppColors.secondary),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.read<TicketProvider>().error ?? 'Erreur inattendue'), 
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _handleAcceptDirect() async {
    final success = await context.read<TicketProvider>().acceptDirectRequest(widget.ticket.id!);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mission acceptée ! Vous êtes maintenant assigné.'), backgroundColor: AppColors.secondary),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<TicketProvider>().error ?? 'Erreur'), backgroundColor: AppColors.error),
      );
    }
  }

  void _handleDeclineDirect() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Refuser la mission ?'),
        content: const Text('Le client devra chercher un autre technicien. Continuer ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Refuser', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final success = await context.read<TicketProvider>().declineDirectRequest(widget.ticket.id!);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mission refusée.'), backgroundColor: AppColors.textSecondary),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<TicketProvider>().error ?? 'Erreur'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<TicketProvider>().isLoading;
    final isPendingAcceptance = widget.ticket.status == 'PENDING_ACCEPTANCE';
    final isAssigned = widget.ticket.status == 'ASSIGNED';
    final isInProgress = widget.ticket.status == 'IN_PROGRESS';
    final isResolved = widget.ticket.status == 'RESOLVED';
    final isClosed = widget.ticket.status == 'CLOSED';

    return Scaffold(
      appBar: AppBar(title: Text('Mission #${widget.ticket.ticketNumber ?? widget.ticket.id}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusBadge(status: widget.ticket.status),
                PriorityChip(priority: widget.ticket.priority),
              ],
            ),
            const SizedBox(height: 16),
            Text(widget.ticket.title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            
            // Info block
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Problème :', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text(widget.ticket.description),
                  const Divider(height: 24),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(child: Text(widget.ticket.location ?? 'Adresse non précisée', style: const TextStyle(fontWeight: FontWeight.w500))),
                    ],
                  ),
                   const SizedBox(height: 8),
                   Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 8),
                      Text('Client ID: ${widget.ticket.clientId}', style: TextStyle(color: AppColors.textSecondary)),
                      if (widget.ticket.finalPrice != null) ...[ 
                        const Spacer(),
                        Text(
                          '${widget.ticket.finalPrice!.toStringAsFixed(0)} MAD',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary, fontSize: 16),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // === STATE-BASED ACTIONS ===

            if (isClosed)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.withOpacity(0.5))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 8),
                        Text('Ticket Clôturé & Payé', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Intervention terminée et paiement reçu du client avec succès.', style: TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Text('Solution Renseignée:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text(widget.ticket.resolution ?? 'Aucune trace de solution', style: const TextStyle(fontSize: 14)),
                  ],
                ),
              )

            else if (isResolved)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue.withOpacity(0.5))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.access_time_filled, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('En attente de paiement', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Vous avez soumis votre résolution. En attente du paiement par le client pour finaliser la mission.', style: TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Text('Solution Renseignée:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text(widget.ticket.resolution ?? 'Aucune trace de solution', style: const TextStyle(fontSize: 14)),
                  ],
                ),
              )

            else if (isPendingAcceptance)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: const Text(
                      '🔔 Le client vous a directement choisi pour cette mission. Veuillez confirmer votre disponibilité rapidement.',
                      style: TextStyle(fontSize: 13, color: Colors.amber),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: isLoading ? null : _handleDeclineDirect,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Refuser'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomButton(
                          text: 'Accepter',
                          onPressed: _handleAcceptDirect,
                          isLoading: isLoading,
                          icon: Icons.check,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  )
                ],
              )

            else if (isAssigned)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                    ),
                    child: const Text(
                      '📌 Cette mission vous a été assignée. Confirmez le début de l\'intervention pour notifier le client.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'Démarrer la mission',
                    onPressed: _handleStartMission,
                    isLoading: isLoading,
                    icon: Icons.play_circle_outline,
                    color: AppColors.primary,
                  ),
                ],
              )

            else if (isInProgress)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: const Text(
                      '🔧 Mission en cours. Renseignez votre rapport d\'intervention ci-dessous une fois terminé.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Rapport d\'intervention', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _resolutionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Que s\'est-il passé ? Actions effectuées, pièces remplacées...',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 32),
                  CustomButton(
                    text: AppStrings.resolve,
                    onPressed: _handleResolve,
                    isLoading: isLoading,
                    icon: Icons.check_circle_outline,
                    color: AppColors.secondary,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
