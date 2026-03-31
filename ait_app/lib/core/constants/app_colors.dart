import 'package:flutter/material.dart';

/// Palette de couleurs officielle de l'application AIT
class AppColors {
  AppColors._();

  // Couleurs principales
  static const Color primary = Color(0xFF1A73E8);        // Bleu tech professionnel
  static const Color primaryDark = Color(0xFF1557B0);    // Bleu foncé (gradient)
  static const Color primaryLight = Color(0xFFE8F0FE);   // Bleu très clair pour les fonds
  static const Color secondary = Color(0xFF00C896);      // Vert succès/disponible
  static const Color accent = Color(0xFFFF6B35);         // Orange urgence/action

  // Couleurs de fond
  static const Color background = Color(0xFFF8FAFF);     // Bleu très clair
  static const Color surface = Color(0xFFFFFFFF);        // Blanc
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Couleurs de texte
  static const Color textPrimary = Color(0xFF1C2B4A);    // Bleu nuit
  static const Color textSecondary = Color(0xFF6B7A99);  // Gris bleuté
  static const Color textHint = Color(0xFFB0BEC5);

  // États des tickets
  static const Color statusOpen = Color(0xFFFF6B35);       // Orange → OPEN
  static const Color statusInProgress = Color(0xFF1A73E8); // Bleu → IN_PROGRESS
  static const Color statusResolved = Color(0xFF2196F3);   // Bleu clair → RESOLVED (Attente paiement)
  static const Color statusClosed = Color(0xFF00C896);     // Vert → CLOSED (Payé)

  // Priorités
  static const Color priorityHigh = Color(0xFFE53935);     // Rouge → HIGH/CRITICAL
  static const Color priorityMedium = Color(0xFFFF6B35);   // Orange → MEDIUM
  static const Color priorityLow = Color(0xFF00C896);      // Vert → LOW

  // Erreur et statuts
  static const Color error = Color(0xFFE53935);
  static const Color success = secondary;
  static const Color warning = golden;

  // Divers
  static const Color golden = Color(0xFFFFB300);           // Étoiles rating
  static const Color divider = Color(0xFFE8EAF0);
  static const Color shadow = Color(0x1A1A73E8);

  // Gradient AppBar
  static const LinearGradient appBarGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primary, primaryDark],
  );

  // Gradient bouton principal
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  // Couleur selon statut ticket
  static Color getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'OPEN':
        return statusOpen;
      case 'PENDING_ACCEPTANCE':
        return Colors.amber.shade700; // Orange clair pour l'attente
      case 'OPEN_FOR_BIDS':
        return Colors.purple.shade400; // Violet
      case 'ASSIGNED':
        return Colors.cyan.shade600; // Cyan foncé
      case 'IN_PROGRESS':
        return statusInProgress;
      case 'RESOLVED':
        return statusResolved;
      case 'CLOSED':
        return statusClosed;
      default:
        return textSecondary;
    }
  }

  // Couleur selon priorité
  static Color getPriorityColor(String priority) {
    switch (priority.toUpperCase()) {
      case 'CRITICAL':
      case 'HIGH':
        return priorityHigh;
      case 'MEDIUM':
        return priorityMedium;
      case 'LOW':
        return priorityLow;
      default:
        return textSecondary;
    }
  }
}
