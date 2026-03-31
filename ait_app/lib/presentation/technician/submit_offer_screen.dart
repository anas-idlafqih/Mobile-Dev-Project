import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../data/models/ticket_model.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/custom_button.dart';

class SubmitOfferScreen extends StatefulWidget {
  final TicketModel ticket;

  const SubmitOfferScreen({super.key, required this.ticket});

  @override
  State<SubmitOfferScreen> createState() => _SubmitOfferScreenState();
}

class _SubmitOfferScreenState extends State<SubmitOfferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _priceController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _submitOffer() async {
    if (_formKey.currentState?.validate() ?? false) {
      final authProvider = context.read<AuthProvider>();
      final techId = authProvider.user?.id;

      if (techId == null) return;

      final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
      final message = _messageController.text.trim();

      setState(() => _isSubmitting = true);

      final success = await context.read<TicketProvider>().submitOffer(
            widget.ticket.id!,
            techId,
            price,
            message,
          );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Offre envoyée ! Retournez au marché.'), backgroundColor: AppColors.secondary),
        );
        Navigator.pop(context); // Retour vers Job Market
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(context.read<TicketProvider>().error ?? 'Erreur inattendue'),
              backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de la mission'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Infos du ticket
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Row(
                     children: [
                        const Icon(Icons.warning, color: AppColors.error, size: 28),
                        const SizedBox(width: 8),
                        Expanded(child: Text(widget.ticket.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                     ],
                   ),
                   const SizedBox(height: 16),
                   const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                   const SizedBox(height: 4),
                   Text(widget.ticket.description),
                   const Divider(height: 32),
                   Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                           const Text('Localisation', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary, fontSize: 12)),
                           Text(widget.ticket.location ?? 'Non précisé', style: const TextStyle(fontSize: 14)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Priorité', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary, fontSize: 12)),
                            Text(widget.ticket.priorityLabel, style: const TextStyle(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.bold)),
                          ],
                        )
                     ],
                   ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text('Faire une Offre', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Form(
               key: _formKey,
               child: Column(
                  children: [
                     // Montant proposé
                    TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Votre Prix (MAD)',
                        prefixIcon: Icon(Icons.monetization_on_outlined),
                      ),
                      validator: (value) {
                         if (value == null || value.isEmpty) return 'Entrez un prix';
                         if (double.tryParse(value) == null) return 'Prix invalide';
                         return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Message
                    TextFormField(
                      controller: _messageController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Message pour le client (Optionnel)',
                        hintText: 'ex: Je peux être là dans 15 minutes !',
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    CustomButton(
                      text: 'Soumettre mon offre',
                      onPressed: _isSubmitting ? null : _submitOffer,
                      icon: Icons.check,
                      isLoading: _isSubmitting,
                    )
                  ],
               ),
            )
          ],
        ),
      ),
    );
  }
}
