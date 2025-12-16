import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'البطل البيئي',
      debugShowCheckedModeBanner: false,

      // CORRIGE L'ERREUR DE CLAVIER SUR CHROME
      useInheritedMediaQuery: true,

      // Langue arabe + support RTL
      locale: const Locale('ar'),
      supportedLocales: const [
        Locale('ar'), // arabe
        Locale('en'), // anglais (au cas où)
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Thème moderne Material 3
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Cairo', // (optionnel : ajoute la police Cairo pour un look encore plus pro)
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),

      // Page de démarrage
      home: const LoginScreen(),
    );
  }
}