import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import 'custom_button.dart';

class PaymentBottomSheet extends StatefulWidget {
  final double amount;
  final VoidCallback onPaymentSuccess;

  const PaymentBottomSheet({
    super.key,
    required this.amount,
    required this.onPaymentSuccess,
  });

  @override
  State<PaymentBottomSheet> createState() => _PaymentBottomSheetState();
}

class _PaymentBottomSheetState extends State<PaymentBottomSheet> {
  bool _isProcessing = false;

  void _simulatePayment() async {
    setState(() => _isProcessing = true);
    
    // Simuler le délai de validation bancaire
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;
    
    // Succès
    widget.onPaymentSuccess();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Poignée du BottomSheet
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // En-tête
          const Icon(Icons.payment, size: 48, color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            'Confirmation de Paiement',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Le paiement sera prélevé sur votre carte enregistrée.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          // Carte de Crédit Simulée
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Icon(Icons.credit_card, color: Colors.white, size: 28),
                    Text('VISA', style: TextStyle(color: Colors.white.withOpacity(0.9), fontWeight: FontWeight.bold, fontSize: 18, fontStyle: FontStyle.italic)),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  '**** **** **** 4242',
                  style: TextStyle(color: Colors.white, fontSize: 22, letterSpacing: 2),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('VOTRE NOM', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                    Text('12/26', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Montant
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Montant à régler : ', style: TextStyle(fontSize: 16)),
                Text(
                  DateFormatter.formatMAD(widget.amount),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Action
          CustomButton(
            text: _isProcessing ? 'Validation en cours...' : 'Confirmer et Payer',
            onPressed: _simulatePayment,
            isLoading: _isProcessing,
            icon: Icons.lock_outline,
            color: AppColors.primary,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
