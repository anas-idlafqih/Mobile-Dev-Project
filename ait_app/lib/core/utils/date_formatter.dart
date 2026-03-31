import 'package:intl/intl.dart';

/// Utilitaires de formatage de dates et monnaie pour AIT (marché marocain)
class DateFormatter {
  DateFormatter._();

  static final DateFormat _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final DateFormat _timeFormat = DateFormat('HH:mm', 'fr_FR');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy', 'fr_FR');

  /// Formater une date complète avec heure : "30/03/2025 14:30"
  static String formatDateTime(DateTime? date) {
    if (date == null) return 'Non défini';
    return _dateTimeFormat.format(date);
  }

  /// Formater uniquement la date : "30/03/2025"
  static String formatDate(DateTime? date) {
    if (date == null) return 'Non défini';
    return _dateFormat.format(date);
  }

  /// Formater uniquement l'heure : "14:30"
  static String formatTime(DateTime? date) {
    if (date == null) return '';
    return _timeFormat.format(date);
  }

  /// Formater mois et année : "Mars 2025"
  static String formatMonthYear(DateTime? date) {
    if (date == null) return '';
    return _monthYear.format(date);
  }

  /// Parser une date depuis String ISO 8601
  static DateTime? parseDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      return DateTime.parse(dateStr);
    } catch (e) {
      return null;
    }
  }

  /// Durée depuis maintenant (ex: "il y a 2 heures")
  static String timeAgo(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return "À l'instant";
    if (diff.inMinutes < 60) return "il y a ${diff.inMinutes} min";
    if (diff.inHours < 24) return "il y a ${diff.inHours}h";
    if (diff.inDays < 7) return "il y a ${diff.inDays}j";
    return formatDate(date);
  }

  /// Formater un montant en MAD
  static String formatMAD(double? amount) {
    if (amount == null) return '—';
    return '${amount.toStringAsFixed(2)} MAD';
  }

  /// Formater un montant entier en MAD
  static String formatMADInt(int? amount) {
    if (amount == null) return '—';
    return '$amount MAD';
  }
}
