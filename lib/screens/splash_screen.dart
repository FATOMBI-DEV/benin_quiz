import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import 'package:benin_quiz/screens/home_screen.dart';

// Idées d'améliorations
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initialiserApplication();
  }

  Future<void> _initialiserApplication() async {
    // Charger les données en arrière-plan
    await Future.wait([
      _chargerPreferences(),
      _verifierAbonnement(),
      _preparerDonnees(),
    ]);
    
    // Attendre l'animation (minimum 3 sec)
    await Future.delayed(const Duration(seconds: 3));
    
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  Future<void> _chargerPreferences() async {
    // Charger les préférences utilisateur
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> _verifierAbonnement() async {
    // Vérifier le statut d'abonnement
  }

  Future<void> _preparerDonnees() async {
    // Préparer les données du jeu
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFF6B4E),
              Color(0xFFFFB347),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo animé
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFFB347),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/benin_logo.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ).animate()
                .scale(duration: 600.ms, curve: Curves.easeOutBack)
                .then()
                .rotate(duration: 400.ms),
              
              const SizedBox(height: 40),
              
              // Titre animé
              const Text(
                'BÉNIN QUIZ',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ).animate()
                .fadeIn(duration: 800.ms, delay: 200.ms)
                .slideY(begin: 0.3, end: 0),
              
              const SizedBox(height: 20),
              
              // Sous-titre animé
              const Text(
                'Testez vos connaissances sur le Bénin',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ).animate()
                .fadeIn(duration: 800.ms, delay: 400.ms),
              
              const SizedBox(height: 50),
              
              // Animation Lottie
              SizedBox(
                width: 100,
                height: 100,
                child: Lottie.asset(
                  'assets/animations/loading.json',
                  repeat: true,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Indicateur de chargement (optionnel)
              Text(
                'Chargement...',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 14,
                ),
              ).animate()
                .fadeIn(duration: 800.ms, delay: 800.ms),
            ],
          ),
        ),
      ),
    );
  }
}