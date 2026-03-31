/// Chaînes de caractères statiques de l'application AIT
class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'AIT';
  static const String appFullName = 'Assistance Informatique à Domicile';
  static const String appTagline = 'Votre tech, à domicile';

  // Auth
  static const String login = 'Se connecter';
  static const String register = "S'inscrire";
  static const String logout = 'Se déconnecter';
  static const String email = 'Email';
  static const String password = 'Mot de passe';
  static const String fullName = 'Nom complet';
  static const String username = "Nom d'utilisateur";
  static const String phone = 'Téléphone';
  static const String city = 'Ville';
  static const String address = 'Adresse';
  static const String noAccount = 'Pas encore inscrit ? ';
  static const String createAccount = 'Créer mon compte';
  static const String alreadyAccount = 'Déjà un compte ? ';

  // Navigation
  static const String home = 'Accueil';
  static const String myTickets = 'Mes Tickets';
  static const String notifications = 'Notifications';
  static const String profile = 'Profil';
  static const String myMissions = 'Mes Missions';
  static const String dashboard = 'Dashboard';
  static const String technicians = 'Techniciens';
  static const String users = 'Utilisateurs';

  // Tickets
  static const String ticket = 'Ticket';
  static const String createTicket = 'Demander une assistance';
  static const String newTicket = 'Nouveau ticket';
  static const String title = 'Titre';
  static const String description = 'Description';
  static const String category = 'Catégorie';
  static const String priority = 'Priorité';
  static const String severity = 'Sévérité';
  static const String location = 'Localisation';
  static const String estimatedPrice = 'Prix estimé (MAD)';
  static const String resolution = 'Description de la solution';

  // Statuts
  static const String open = 'Ouvert';
  static const String inProgress = 'En cours';
  static const String resolved = 'Résolu';
  static const String closed = 'Fermé';

  // Priorités
  static const String low = 'Faible';
  static const String medium = 'Moyen';
  static const String high = 'Élevé';
  static const String critical = 'Critique';

  // Catégories
  static const List<String> categories = [
    'PC / Laptop',
    'Réseau / Internet',
    'Imprimante',
    'Logiciel',
    'Virus / Sécurité',
    'Sauvegarde / Données',
    'Autre',
  ];

  // Actions
  static const String submit = 'Soumettre';
  static const String cancel = 'Annuler';
  static const String confirm = 'Confirmer';
  static const String save = 'Enregistrer';
  static const String delete = 'Supprimer';
  static const String assign = 'Assigner';
  static const String resolve = 'Marquer comme Résolu';
  static const String pay = 'Confirmer et Payer';
  static const String rate = 'Évaluer le technicien';
  static const String markAllRead = 'Tout marquer comme lu';

  // Messages
  static const String loading = 'Chargement...';
  static const String noData = 'Aucune donnée disponible';
  static const String noTickets = 'Aucun ticket pour le moment';
  static const String noNotifications = 'Aucune notification';
  static const String errorNetwork = 'Erreur de connexion au serveur';
  static const String errorGeneric = 'Une erreur est survenue';
  static const String successLogin = 'Connexion réussie';
  static const String successCreate = 'Créé avec succès';
  static const String successUpdate = 'Mis à jour avec succès';
  static const String invalidCredentials = 'Email ou mot de passe incorrect';

  // Validation
  static const String requiredField = 'Ce champ est obligatoire';
  static const String invalidEmail = 'Email invalide';
  static const String passwordTooShort = 'Minimum 6 caractères';
}
