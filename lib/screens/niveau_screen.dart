import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:benin_quiz/models/niveau.dart';
import 'package:benin_quiz/providers/game_provider.dart';
import 'package:benin_quiz/screens/quiz_screen.dart';
import 'package:benin_quiz/screens/inscription_screen.dart';
import 'package:benin_quiz/screens/abonnement_screen.dart';
import 'package:benin_quiz/widgets/progress_indicator.dart';

class NiveauScreen extends StatelessWidget {
  const NiveauScreen({super.key});

  // 🔥 Fonction pour calculer le niveau selon les VRAIS seuils
  int _calculerNiveauSelonPoints(int points) {
    if (points < 100) return 1;
    if (points < 250) return 2;
    if (points < 500) return 3;
    if (points < 800) return 4;
    if (points < 1200) return 5;
    if (points < 1700) return 6;
    if (points < 2300) return 7;
    if (points < 3000) return 8;
    if (points < 4000) return 9;
    if (points < 5200) return 10;
    if (points < 6500) return 11;
    if (points < 8000) return 12;
    if (points < 10000) return 13;
    if (points < 12500) return 14;
    if (points < 15500) return 15;
    if (points < 19000) return 16;
    if (points < 23000) return 17;
    if (points < 28000) return 18;
    if (points < 35000) return 19;
    return 20;
  }

  // 🔥 Fonction pour obtenir le seuil du niveau suivant
  int _getSeuilProchainNiveau(int niveau) {
    switch (niveau) {
      case 1: return 100;
      case 2: return 250;
      case 3: return 500;
      case 4: return 800;
      case 5: return 1200;
      case 6: return 1700;
      case 7: return 2300;
      case 8: return 3000;
      case 9: return 4000;
      case 10: return 5200;
      case 11: return 6500;
      case 12: return 8000;
      case 13: return 10000;
      case 14: return 12500;
      case 15: return 15500;
      case 16: return 19000;
      case 17: return 23000;
      case 18: return 28000;
      case 19: return 35000;
      default: return 35000;
    }
  }

  // 🔥 Fonction pour calculer la progression vers le niveau suivant
  double _calculerProgressionVersNiveau(int pointsActuels, int niveauActuel) {
    final int seuilActuel = _getSeuilProchainNiveau(niveauActuel - 1);
    final int seuilSuivant = _getSeuilProchainNiveau(niveauActuel);
    
    final double progression = (pointsActuels - seuilActuel) / 
                               (seuilSuivant - seuilActuel);
    
    return progression.clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    final niveaux = Niveau.getNiveaux(gameProvider.user.points);
    
    // Calculer le niveau réel selon les points
    final int niveauReel = _calculerNiveauSelonPoints(gameProvider.user.points);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choisissez votre niveau'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.deepOrange.shade400,
                Colors.orange.shade400,
              ],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.orange.shade50,
              Colors.white,
            ],
          ),
        ),
        child: Column(
          children: [
            // En-tête avec progression (CORRIGÉ)
            _buildHeader(gameProvider, niveauReel),
            
            // Liste des niveaux
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: niveaux.length,
                itemBuilder: (context, index) {
                  return _buildNiveauCard(
                    context, 
                    niveaux[index], 
                    gameProvider, 
                    index, 
                    niveauReel
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(GameProvider provider, int niveauReel) {
    final int pointsActuels = provider.user.points;
    final int seuilProchain = _getSeuilProchainNiveau(niveauReel);
    final double progression = _calculerProgressionVersNiveau(pointsActuels, niveauReel);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Votre progression',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Niveau $niveauReel',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$pointsActuels / $seuilProchain pts',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 6),
                // Barre de progression compacte
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progression,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.deepOrange),
                    minHeight: 4,
                  ),
                ),
                const SizedBox(height: 6),
                // Statut du compte
                _buildStatutBadge(provider),
              ],
            ),
          ),
          CustomProgressIndicator(
            value: progression * 100,
            maxValue: 100,
            size: 50,
            color: Colors.deepOrange,
          ),
        ],
      ),
    );
  }

  // Badge de statut (inscrit/abonné)
  Widget _buildStatutBadge(GameProvider provider) {
    if (provider.user.estAbonne) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.amber,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspace_premium, color: Colors.white, size: 12),
            SizedBox(width: 2),
            Text(
              'PREMIUM',
              style: TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    } else if (provider.user.estInscrit) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person, color: Colors.white, size: 12),
            SizedBox(width: 2),
            Text(
              'INSCRIT',
              style: TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox();
  }

  Widget _buildNiveauCard(
    BuildContext context, 
    Niveau niveau, 
    GameProvider provider, 
    int index,
    int niveauReel,
  ) {
    // Vérifier si les points sont suffisants pour ce niveau
    final bool pointsSuffisants = provider.user.points >= niveau.seuilPoints;
    
    // Vérifier si le niveau est complété
    final bool estComplete = provider.niveauxCompletes[niveau.numero] ?? false;
    
    // Badge "NOUVEAU" pour le niveau maximum jouable
    final bool showNewBadge = niveau.numero == niveauReel && pointsSuffisants;
    
    // Calculer le manque de points si nécessaire
    final int pointsManquants = (niveau.seuilPoints - provider.user.points).clamp(0, double.infinity).toInt();

    return GestureDetector(
      onTap: pointsSuffisants
          ? () {
              _naviguerVersNiveau(context, provider, niveau.numero);
            }
          : () {
              _montrerMessageVerrouillage(context, niveau.numero, pointsManquants);
            },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              niveau.couleur.withOpacity(pointsSuffisants ? 0.8 : 0.4),
              niveau.couleur.withOpacity(pointsSuffisants ? 1.0 : 0.5),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: niveau.couleur.withOpacity(pointsSuffisants ? 0.3 : 0.1),
              blurRadius: 8,
              spreadRadius: 1,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Contenu principal
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Numéro du niveau
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${niveau.numero}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  
                  // Titre
                  Text(
                    niveau.titre,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  
                  // Difficulté
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      niveau.difficulte,
                      style: const TextStyle(
                        fontSize: 8,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  
                  // Points requis
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.stars,
                        color: Colors.amber,
                        size: 12,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${niveau.seuilPoints} pts',
                        style: TextStyle(
                          fontSize: 10,
                          color: pointsSuffisants ? Colors.white : Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  
                  // Indicateur de complétion
                  if (estComplete)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'COMPLÉTÉ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 7,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Overlay si points insuffisants
            if (!pointsSuffisants)
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$pointsManquants pts',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            
            // Badge "NOUVEAU"
            if (showNewBadge)
              Positioned(
                top: 5,
                right: 5,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'NOUVEAU',
                    style: TextStyle(
                      fontSize: 7,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ).animate().fadeIn(
        duration: 400.ms,
        delay: (50 * index).ms,
      ).scale(
        duration: 300.ms,
        curve: Curves.easeOutBack,
      ),
    );
  }

  // Naviguer vers le niveau approprié
  void _naviguerVersNiveau(BuildContext context, GameProvider provider, int niveau) {
    if (niveau == 2 && !provider.user.estInscrit) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const InscriptionScreen()),
      );
    } else if (niveau > 2 && !provider.user.estAbonne) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AbonnementScreen()),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => QuizScreen(niveau: niveau),
        ),
      );
    }
  }

  // Afficher message de verrouillage
  void _montrerMessageVerrouillage(BuildContext context, int niveau, int pointsManquants) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Il te manque $pointsManquants points pour débloquer le niveau $niveau'),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}