import 'package:flutter/material.dart';
import '../../data/services/provider_service.dart';
import '../../data/services/user_service.dart';
import '../../data/models/user_model.dart';
import '../../core/constants/app_colors.dart';

class AdminProvidersScreen extends StatefulWidget {
  const AdminProvidersScreen({super.key});

  @override
  State<AdminProvidersScreen> createState() => _AdminProvidersScreenState();
}

class _AdminProvidersScreenState extends State<AdminProvidersScreen> {
  final ProviderService _providerService = ProviderService();
  final UserService _userService = UserService();
  List<UserModel> _providers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProviders();
  }

  Future<void> _loadProviders() async {
    setState(() => _isLoading = true);
    try {
      final providers = await _providerService.getAllProviders();
      if (mounted) {
        setState(() {
          // Filtrer localement pour s'assurer de n'avoir que des techniciens
          _providers = providers.where((p) => p.role == 'TECHNICIEN').toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showProviderDialog({UserModel? provider}) {
    final isEditing = provider != null;
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: provider?.fullName ?? '');
    final emailCtrl = TextEditingController(text: provider?.email ?? '');
    final pwdCtrl = TextEditingController();
    final specCtrl = TextEditingController(text: provider?.specialization ?? '');
    final cityCtrl = TextEditingController(text: provider?.city ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Modifier Technicien' : 'Nouveau Technicien'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   TextFormField(
                     controller: nameCtrl,
                     decoration: const InputDecoration(labelText: 'Nom complet'),
                     validator: (v) => v!.isEmpty ? 'Requis' : null,
                   ),
                   const SizedBox(height: 8),
                   TextFormField(
                     controller: emailCtrl,
                     decoration: const InputDecoration(labelText: 'Email'),
                     validator: (v) => v!.isEmpty ? 'Requis' : null,
                   ),
                   const SizedBox(height: 8),
                   if (!isEditing) ...[
                     TextFormField(
                       controller: pwdCtrl,
                       decoration: const InputDecoration(labelText: 'Mot de passe initial'),
                       validator: (v) => v!.isEmpty ? 'Requis' : null,
                     ),
                     const SizedBox(height: 8),
                   ],
                   TextFormField(
                     controller: specCtrl,
                     decoration: const InputDecoration(labelText: 'Spécialisation'),
                   ),
                   const SizedBox(height: 8),
                   TextFormField(
                     controller: cityCtrl,
                     decoration: const InputDecoration(labelText: 'Ville'),
                   ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () async {
                 if (formKey.currentState!.validate()) {
                    Navigator.pop(context);
                    setState(() => _isLoading = true);

                    try {
                       if (isEditing) {
                          final updatedProvider = UserModel(
                            id: provider.id,
                            fullName: nameCtrl.text.trim(),
                            email: emailCtrl.text.trim(),
                            username: provider.username,
                            role: provider.role,
                            specialization: specCtrl.text.trim(),
                            city: cityCtrl.text.trim(),
                            isActive: provider.isActive,
                            isAvailable: provider.isAvailable,
                          );
                          await _userService.updateUser(provider.id!, updatedProvider);
                          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Technicien modifié avec succès')));
                       } else {
                          final newProvider = UserModel(
                            fullName: nameCtrl.text.trim(),
                            email: emailCtrl.text.trim(),
                            password: pwdCtrl.text,
                            username: nameCtrl.text.trim().replaceAll(' ', ''),
                            role: 'TECHNICIEN',
                            specialization: specCtrl.text.trim(),
                            city: cityCtrl.text.trim(),
                            isActive: true,
                            isAvailable: true,
                          );
                          await _providerService.createProvider(newProvider);
                          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Technicien ajouté avec succès')));
                       }
                       _loadProviders();
                    } catch (e) {
                       if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur : $e')));
                          setState(() => _isLoading = false);
                       }
                    }
                 }
              }, 
              child: Text(isEditing ? 'Enregistrer' : 'Créer'),
            )
          ],
        );
      }
    );
  }

  void _deleteProvider(int id) async {
     try {
        await _providerService.deleteProvider(id);
        _loadProviders();
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Technicien supprimé/désactivé avec succès')));
        }
     } catch(e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
     }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des Techniciens')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProviderDialog(),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _providers.isEmpty
              ? const Center(child: Text('Aucun technicien trouvé'))
              : RefreshIndicator(
                  onRefresh: _loadProviders,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _providers.length,
                    itemBuilder: (context, index) {
                      final p = _providers[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                           leading: CircleAvatar(child: Text(p.initials, style: const TextStyle(fontSize: 14))),
                           title: Text(p.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                           subtitle: Text('${p.specialization ?? "Généraliste"} • Note: ${p.averageRating?.toStringAsFixed(1) ?? "N/A"}'),
                           trailing: Row(
                             mainAxisSize: MainAxisSize.min,
                             children: [
                               IconButton(
                                 icon: const Icon(Icons.edit, color: AppColors.primary),
                                 onPressed: () => _showProviderDialog(provider: p),
                               ),
                               IconButton(
                                 icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                 onPressed: () {
                                    showDialog(
                                      context: context, 
                                      builder: (_) => AlertDialog(
                                        title: const Text('Confirmer'),
                                        content: Text('Supprimer/Désactiver le technicien ${p.fullName} ?'),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(_), child: const Text('Annuler')),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                            onPressed: () {
                                               Navigator.pop(_);
                                               _deleteProvider(p.id!);
                                            }, 
                                            child: const Text('Confirmer'),
                                          ),
                                        ],
                                      )
                                    );
                                 },
                               ),
                             ],
                           ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
