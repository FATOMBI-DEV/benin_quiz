import 'package:flutter/material.dart';

class AppConstants {
  // Couleurs
  static const Color primaryColor = Color(0xFFFF6B4E);
  static const Color secondaryColor = Color(0xFFFFB347);
  static const Color accentColor = Color(0xFF4CAF50);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryColor, secondaryColor],
  );
  
  // Textes
  static const String appName = 'Bénin Quiz';
  static const String appTagline = 'Testez vos connaissances sur le Bénin';
  
  // Points
  static const int pointsParBonneReponse = 10;
  static const int penaliteMauvaiseReponse = 5;
  static const int pointsPourNiveauSuivant = 100;
  
  // Niveaux
  static const int nombreNiveaux = 20;
  static const int questionsParNiveau = 20;
  
  // Catégories
  static const List<String> categories = [
    'Histoire',
    'Géographie',
    'Culture',
    'Traditions',
    'Politique',
    'Football',
    'Personnalités',
    'Gastronomie',
    'Musique',
    'Art',
  ];
  
  // Messages d'encouragement
  static const List<String> messagesSucces = [
    'Excellent !',
    'Bravo !',
    'Parfait !',
    'Continuez comme ça !',
    'Vous êtes incollable !',
    'Impressionnant !',
    'Savant !',
  ];
  
  static const List<String> messagesEchec = [
    'Dommage !',
    'Presque !',
    'Réessayez !',
    'La prochaine sera la bonne !',
    'Ne lâchez pas !',
    'Vous y êtes presque !',
    'Continuez à apprendre !',
  ];
  
  // Animations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Curve animationCurve = Curves.easeInOut;
}

class AppStrings {
  static const String beninCapital = 'Porto-Novo';
  static const String beninPresident = 'Patrice Talon';
  static const String beninIndependence = '1960-08-01';
  
  // Phrases célèbres
  static const String proverbeBeninois = 'Le savoir est une richesse qui ne s\'épuise jamais.';
}