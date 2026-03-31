import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app.dart';

void main() async {
  // Garantir l'initialisation des bindings Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // Forcer l'orientation en portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialiser les données de formatage de dates pour le français
  await initializeDateFormatting('fr_FR', null);

  // Lancer l'application
  runApp(const AitApp());
}
