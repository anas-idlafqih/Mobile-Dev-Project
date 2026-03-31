import 'package:flutter/material.dart';
import '../../data/services/user_service.dart';
import '../../data/models/user_model.dart';
import '../../core/constants/app_colors.dart';
import '../../data/services/api_service.dart';
import '../../core/constants/api_constants.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final UserService _userService = UserService();
  final ApiService _apiService = ApiService();
  List<UserModel> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final allUsers = await _userService.getAllUsers();
      if (mounted) {
        setState(() {
          _users = allUsers.where((u) => u.role == 'CLIENT').toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _toggleUserStatus(UserModel user) async {
    final newStatus = user.isActive == true ? false : true;
    final url = newStatus ? ApiConstants.activateUser(user.id!) : ApiConstants.deactivateUser(user.id!);
    
    try {
      await _apiService.put(url);
      _loadUsers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(newStatus ? 'Compte activé' : 'Compte désactivé')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur : $e')));
    }
  }

  void _showUserDialog({UserModel? user}) {
    final isEditing = user != null;
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: user?.fullName ?? '');
    final emailCtrl = TextEditingController(text: user?.email ?? '');
    final phoneCtrl = TextEditingController(text: user?.phone ?? '');
    final pwdCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Modifier Client' : 'Nouveau Client'),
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
                   TextFormField(
                     controller: phoneCtrl,
                     decoration: const InputDecoration(labelText: 'Téléphone'),
                   ),
                   if (!isEditing) ...[
                     const SizedBox(height: 8),
                     TextFormField(
                       controller: pwdCtrl,
                       decoration: const InputDecoration(labelText: 'Mot de passe initial'),
                       validator: (v) => v!.isEmpty ? 'Requis' : null,
                     ),
                   ]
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
                         final updated = UserModel(
                           id: user.id,
                           fullName: nameCtrl.text.trim(),
                           email: emailCtrl.text.trim(),
                           phone: phoneCtrl.text.trim(),
                           username: user.username,
                           role: user.role,
                           isActive: user.isActive,
                         );
                         await _userService.updateUser(user.id!, updated);
                         if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Client modifié')));
                       } else {
                         final newUser = UserModel(
                            fullName: nameCtrl.text.trim(),
                            email: emailCtrl.text.trim(),
                            password: pwdCtrl.text,
                            username: nameCtrl.text.trim().replaceAll(' ', ''),
                            role: 'CLIENT',
                            phone: phoneCtrl.text.trim(),
                            isActive: true,
                         );
                         await _userService.register(newUser);
                         if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Client ajouté')));
                       }
                       _loadUsers();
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

  void _deleteUser(int id) async {
    try {
      final url = '${ApiConstants.users}/$id';
      await _apiService.delete(url);
      _loadUsers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Client supprimé avec succès')));
      }
    } catch(e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des Clients')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showUserDialog(),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
              ? const Center(child: Text('Aucun client trouvé'))
              : RefreshIndicator(
                  onRefresh: _loadUsers,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _users.length,
                    itemBuilder: (context, index) {
                      final u = _users[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                           leading: CircleAvatar(child: Text(u.initials)),
                           title: Text(u.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                           subtitle: Text('${u.email}\nTel: ${u.phone ?? "N/A"}'),
                           isThreeLine: true,
                           trailing: Row(
                             mainAxisSize: MainAxisSize.min,
                             children: [
                               Switch(
                                 value: u.isActive ?? true,
                                 onChanged: (val) => _toggleUserStatus(u),
                                 activeColor: AppColors.secondary,
                               ),
                               IconButton(
                                 icon: const Icon(Icons.edit, color: AppColors.primary),
                                 onPressed: () => _showUserDialog(user: u),
                               ),
                               IconButton(
                                 icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                 onPressed: () {
                                    showDialog(
                                      context: context, 
                                      builder: (_) => AlertDialog(
                                        title: const Text('Confirmer'),
                                        content: Text('Supprimer définitivement le client ${u.fullName} ?'),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(_), child: const Text('Annuler')),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                            onPressed: () {
                                               Navigator.pop(_);
                                               _deleteUser(u.id!);
                                            }, 
                                            child: const Text('Supprimer'),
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
