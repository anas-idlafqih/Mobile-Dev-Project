import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/ticket_provider.dart';
import '../../data/models/ticket_offer_model.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/custom_button.dart';

class BiddingWaitingScreen extends StatefulWidget {
  final int ticketId;

  const BiddingWaitingScreen({super.key, required this.ticketId});

  @override
  State<BiddingWaitingScreen> createState() => _BiddingWaitingScreenState();
}

class _BiddingWaitingScreenState extends State<BiddingWaitingScreen> with SingleTickerProviderStateMixin {
  Timer? _pollingTimer;
  late AnimationController _radarController;

  @override
  void initState() {
    super.initState();
    // Animation Radar
    _radarController = AnimationController(
       vsync: this,
       duration: const Duration(seconds: 2),
    )..repeat();

    // Polling toutes les 3 secondes
    _fetchOffers(); // Initial fetch
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _fetchOffers();
    });
  }

  void _fetchOffers() {
    context.read<TicketProvider>().fetchOffers(widget.ticketId);
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _radarController.dispose();
    super.dispose();
  }

  void _acceptOffer(TicketOfferModel offer) async {
    // Demander confirmation finale
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Accepter cette offre ?'),
        content: Text('Voulez-vous accepter l\'offre de ${offer.technicianName ?? 'ce technicien'} à ${offer.price} MAD ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Accepter'),
          ),
        ],
      )
    );

    if (confirm != true) return;

    if (!mounted) return;

    final success = await context.read<TicketProvider>().acceptOffer(offer.id!);
    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Offre acceptée ! Le technicien est en route.'), backgroundColor: AppColors.secondary),
      );
      // Retour à l'accueil
      Navigator.pop(context);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<TicketProvider>().error ?? 'Erreur'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final offers = context.watch<TicketProvider>().currentOffers;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recherche de techniciens'),
        centerTitle: true,
      ),
      body: Column(
         children: [
            // Radar Animation UI
            Container(
              height: 200,
              width: double.infinity,
              color: AppColors.background.withOpacity(0.5),
              child: Stack(
                alignment: Alignment.center,
                children: [
                   AnimatedBuilder(
                     animation: _radarController,
                     builder: (context, child) {
                        return Container(
                          width: 50 + (100 * _radarController.value),
                          height: 50 + (100 * _radarController.value),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primary.withOpacity(1.0 - _radarController.value), width: 2),
                          ),
                        );
                     },
                   ),
                   const Icon(Icons.radar, size: 60, color: AppColors.primary),
                   const Positioned(
                     bottom: 20,
                     child: Text('Diffusion de votre demande...', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                   )
                ],
              ),
            ),

            const Divider(height: 1, thickness: 1),

            // Liste des offres (Bids)
            Expanded(
              child: offers.isEmpty
                  ? Center(
                      child: Text(
                        'En attente des premières offres...',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: offers.length,
                      itemBuilder: (context, index) {
                        final offer = offers[index];
                        // Animer l'entrée
                        return TweenAnimationBuilder<double>(
                           tween: Tween(begin: 0.0, end: 1.0),
                           duration: const Duration(milliseconds: 500),
                           builder: (context, val, child) {
                              return Opacity(
                                opacity: val,
                                child: Transform.translate(
                                  offset: Offset(0, 20 * (1 - val)),
                                  child: child,
                                )
                              );
                           },
                           child: Card(
                              elevation: 4,
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                   crossAxisAlignment: CrossAxisAlignment.start,
                                   children: [
                                     Row(
                                       children: [
                                          const CircleAvatar(
                                            radius: 22,
                                            backgroundColor: AppColors.primary,
                                            child: Icon(Icons.person, color: Colors.white, size: 22),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                 Text(
                                                    offer.technicianName ?? 'Technicien',
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                                 ),
                                                 // Star rating
                                                 Row(
                                                   children: List.generate(5, (i) {
                                                     final rating = offer.technicianRating ?? 0.0;
                                                     return Icon(
                                                       i < rating.floor() ? Icons.star : (i < rating ? Icons.star_half : Icons.star_border),
                                                       color: Colors.amber,
                                                       size: 14,
                                                     );
                                                   }),
                                                 ),
                                              ],
                                            ),
                                          ),
                                          // Prix en gros
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                               Text(
                                                  '${offer.price.toStringAsFixed(0)} MAD',
                                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary, fontSize: 20),
                                               ),
                                            ],
                                          )
                                       ],
                                     ),
                                     if (offer.message != null && offer.message!.isNotEmpty) ...[
                                       const SizedBox(height: 10),
                                       Container(
                                         padding: const EdgeInsets.all(10),
                                         decoration: BoxDecoration(
                                           color: Colors.grey.withOpacity(0.08),
                                           borderRadius: BorderRadius.circular(8),
                                         ),
                                         child: Text(
                                           '"${offer.message}"',
                                           style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13),
                                         ),
                                       ),
                                     ],
                                     const SizedBox(height: 12),
                                     SizedBox(
                                       width: double.infinity,
                                       child: ElevatedButton.icon(
                                          onPressed: () => _acceptOffer(offer),
                                          icon: const Icon(Icons.check_circle_outline),
                                          label: const Text('Sélectionner ce technicien'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                          ),
                                       ),
                                     ),
                                   ],
                                ),
                              ),
                           )
                        );
                      },
                    ),
            ),
         ],
      ),
    );
  }
}
