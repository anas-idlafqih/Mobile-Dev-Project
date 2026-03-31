import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../data/models/ticket_model.dart';
import '../../data/models/user_model.dart';
import '../../data/services/user_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../widgets/custom_button.dart';
import 'bidding_waiting_screen.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  
  String? _selectedCategory;
  String _selectedPriority = 'MEDIUM'; // LOW, MEDIUM, HIGH, CRITICAL
  String _selectedSeverity = 'MEDIUM';

  bool _isBiddingMode = true; // Par défaut: Enchères dynamiques
  List<UserModel> _availableTechnicians = [];
  int? _selectedTechnicianId;
  bool _isLoadingTechs = false;

  @override
  void initState() {
    super.initState();
    _fetchTechnicians();
  }

  Future<void> _fetchTechnicians() async {
    setState(() => _isLoadingTechs = true);
    try {
      final techs = await UserService().getAvailableTechnicians();
      setState(() {
        _availableTechnicians = techs;
      });
    } catch (e) {
      debugPrint('Warning: Could not fetch technicians.');
    } finally {
      if (mounted) setState(() => _isLoadingTechs = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _submitTicket() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedCategory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Veuillez sélectionner une catégorie'), backgroundColor: AppColors.error),
        );
        return;
      }

      if (!_isBiddingMode && _selectedTechnicianId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Veuillez sélectionner un technicien précis pour cette demande'), backgroundColor: AppColors.error),
        );
        return;
      }

      FocusScope.of(context).unfocus();

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.user?.id;

      if (userId == null) return;

      final newTicket = TicketModel(
        clientId: userId,
        assignedTechnicianId: _isBiddingMode ? null : _selectedTechnicianId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        priority: _selectedPriority,
        severity: _selectedSeverity,
        location: _locationController.text.trim().isEmpty ? authProvider.user?.address : _locationController.text.trim(),
        requestMode: _isBiddingMode ? 'BIDDING' : 'DIRECT',
        status: _isBiddingMode ? 'OPEN_FOR_BIDS' : 'PENDING_ACCEPTANCE',
      );

      final ticketProvider = context.read<TicketProvider>();
      final success = await ticketProvider.createTicket(newTicket);

      if (!mounted) return;

      if (success) {
        // Le ticket a été ajouté au provider à l'index 0
        final createdTicket = ticketProvider.tickets.first;

        if (_isBiddingMode) {
          // Aller à l'écran du Radar d'enchères
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => BiddingWaitingScreen(ticketId: createdTicket.id!),
            ),
          );
        } else {
          // DIRECT (En attente d'acceptation par le technicien)
          if (_selectedTechnicianId != null) {
            await ticketProvider.assignTicket(createdTicket.id!, _selectedTechnicianId!);
          }

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Demande envoyée ! En attente de l\'acceptation du technicien.'),
              backgroundColor: AppColors.secondary,
            ),
          );
          Navigator.pop(context); // Retour à l'accueil
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ticketProvider.error ?? AppStrings.errorGeneric),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<TicketProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle Demande'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mode d\'Assistance',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              
              // Radio Buttons pour le choix du mode
              RadioListTile<bool>(
                title: const Text('Enchères Dynamiques (Recommandé)'),
                subtitle: const Text('Diffusez à tous les techniciens disponibles et choisissez la meilleure offre.'),
                value: true,
                groupValue: _isBiddingMode,
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
                onChanged: (val) => setState(() => _isBiddingMode = val!),
              ),
              RadioListTile<bool>(
                title: const Text('Sélection Directe'),
                subtitle: const Text('Choisissez vous-même le technicien pour cette tâche.'),
                value: false,
                groupValue: _isBiddingMode,
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
                onChanged: (val) => setState(() => _isBiddingMode = val!),
              ),

              if (!_isBiddingMode) ...[
                const SizedBox(height: 16),
                _isLoadingTechs 
                  ? const Center(child: CircularProgressIndicator())
                  : _availableTechnicians.isEmpty
                    ? const Text('Aucun technicien n\'est disponible actuellement.', style: TextStyle(color: AppColors.error))
                    : DropdownButtonFormField<int>(
                        value: _selectedTechnicianId,
                        decoration: const InputDecoration(labelText: 'Choisissez un Technicien'),
                        items: _availableTechnicians.map((tech) {
                          return DropdownMenuItem(
                            value: tech.id,
                            child: Text('${tech.fullName} - ${tech.specialization ?? 'Généraliste'}'),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedTechnicianId = val),
                      ),
              ],

              const Divider(height: 48, thickness: 1),

              // Titre
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: AppStrings.title,
                  hintText: 'Ex: Écran bleu, Plus d\'internet...',
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? AppStrings.requiredField : null,
              ),
              const SizedBox(height: 16),

              // Catégorie
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: AppStrings.category),
                items: AppStrings.categories.map((cat) {
                  return DropdownMenuItem(value: cat, child: Text(cat));
                }).toList(),
                onChanged: (val) {
                  setState(() => _selectedCategory = val);
                },
              ),
              const SizedBox(height: 16),

              // Priorité
              DropdownButtonFormField<String>(
                value: _selectedPriority,
                decoration: const InputDecoration(labelText: AppStrings.priority),
                items: const [
                  DropdownMenuItem(value: 'LOW', child: Text('Faible - Non bloquant')),
                  DropdownMenuItem(value: 'MEDIUM', child: Text('Moyen - Gênant')),
                  DropdownMenuItem(value: 'HIGH', child: Text('Élevé - Bloquant')),
                  DropdownMenuItem(value: 'CRITICAL', child: Text('Critique - Urgence totale')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedPriority = val);
                },
              ),
              const SizedBox(height: 16),

              // Emplacement / Adresse
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: AppStrings.location,
                  hintText: 'Adresse (vide = profil)',
                ),
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: AppStrings.description,
                  hintText: 'Symptômes, origine du problème...',
                  alignLabelWithHint: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return AppStrings.requiredField;
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Bouton Soumettre
              CustomButton(
                text: _isBiddingMode ? 'Lancer l\'appel d\'offres 🚀' : 'Envoyer la demande',
                onPressed: _submitTicket,
                isLoading: isLoading,
                icon: Icons.send,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
