import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'presentation/auth/splash_screen.dart';

import 'providers/auth_provider.dart';
import 'providers/ticket_provider.dart';
import 'providers/notification_provider.dart';

class AitApp extends StatelessWidget {
  const AitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TicketProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        title: 'AIT - Assistance Informatique',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        
        // Support de la langue française pour les dates (intl) etc.
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('fr', 'FR'), // Français obligatoire
        ],
        locale: const Locale('fr', 'FR'),

        // Point d'entrée de l'application
        home: const SplashScreen(),
      ),
    );
  }
}
