import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import 'custom_button.dart';

class RatingDialog extends StatefulWidget {
  final int providerId;
  final int clientId;
  final String providerName;
  final Function(double rating, String comment) onSubmit;

  const RatingDialog({
    super.key,
    required this.providerId,
    required this.clientId,
    required this.providerName,
    required this.onSubmit,
  });

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  double _rating = 0;
  final _commentController = TextEditingController();
  bool _isSubmitting = false;

  void _handleSubmit() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez attribuer au moins une étoile.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    
    // Call the provided callback which will interface with the RatingService
    await widget.onSubmit(_rating, _commentController.text.trim());
    
    if (mounted) {
      setState(() => _isSubmitting = false);
      Navigator.pop(context, true); // Fermer la modale avec succès
    }
  }

  Widget _buildStars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return IconButton(
          icon: Icon(
            index < _rating ? Icons.star : Icons.star_border,
            color: AppColors.golden,
            size: 40,
          ),
          onPressed: () {
            setState(() {
              _rating = index + 1.0;
            });
          },
        );
      }),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // IconHeader
            const Icon(Icons.recommend, size: 60, color: AppColors.primary),
            const SizedBox(height: 16),
            
            // Titre
            Text(
              'Évaluer ${widget.providerName}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Votre avis aide à maintenir la qualité de nos services.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            
            // Étoiles
            _buildStars(),
            const SizedBox(height: 24),
            
            // Commentaire
            TextField(
              controller: _commentController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Partagez votre expérience (optionnel)...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                filled: true,
                fillColor: AppColors.background,
              ),
            ),
            const SizedBox(height: 32),
            
            // Actions
            CustomButton(
              text: 'Soumettre l\'évaluation',
              onPressed: _handleSubmit,
              isLoading: _isSubmitting,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context, false), // Skip
              child: const Text('Ignorer pour le moment', style: TextStyle(color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}
