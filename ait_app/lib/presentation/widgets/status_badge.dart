import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/ticket_model.dart'; // Pour la traduction des statuts

/// Badge coloré affichant le statut d'un ticket
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    // Utiliser un modèle temporaire pour récupérer le libellé fr
    final tempTicket = TicketModel(
      title: '',
      description: '',
      status: status,
      priority: 'LOW',
    );
    final label = tempTicket.statusLabel;
    final color = AppColors.getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 10,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}
