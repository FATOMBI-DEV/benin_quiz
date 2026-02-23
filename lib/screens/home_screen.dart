import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:benin_quiz/providers/game_provider.dart';
import 'package:benin_quiz/screens/niveau_screen.dart';
import 'package:benin_quiz/screens/classement_screen.dart';
import 'package:benin_quiz/screens/retrait_screen.dart';
// ignore: unused_import
import 'package:benin_quiz/widgets/animated_button.dart';
import 'package:benin_quiz/models/score.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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

  // 🔥 Fonction pour obtenir le seuil du prochain niveau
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

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.orange.shade400,
              Colors.deepOrange.shade800,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header compact
              _buildHeader(context, gameProvider),
              
              // Contenu défilable
              Expanded(
                child: _buildScrollableContent(context, gameProvider),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔥 DESIGN AMÉLIORÉ DU NOM DE L'APPLICATION (VERSION PLUS COMPACTE)
  Widget _buildAppName() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFD700), // Or
            Color(0xFFFFA500), // Orange
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 6),
          const Text(
            'BÉNIN QUIZ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              shadows: [
                Shadow(
                  color: Colors.black45,
                  blurRadius: 3,
                  offset: Offset(1, 1),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.star,
            color: Colors.white,
            size: 18,
          ),
        ],
      ),
    ).animate().shimmer(
      duration: 2000.ms,
      color: Colors.white70,
    );
  }

  Widget _buildHeader(BuildContext context, GameProvider provider) {
    // 🔥 Calcul du niveau réel basé sur les VRAIS seuils
    final int niveauReel = _calculerNiveauSelonPoints(provider.user.points);
    final int pointsActuels = provider.user.points;
    final int seuilProchain = _getSeuilProchainNiveau(niveauReel);
    final double progression = pointsActuels / seuilProchain;
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Première ligne : Nom app et solde
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildAppName(),
              
              // Solde (cliquable)
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RetraitScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade700.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green.shade400, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on, color: Colors.green, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${provider.wallet.balance} F',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Deuxième ligne : Nom joueur et points
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Nom joueur avec badge
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person, color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    provider.user.nom,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusBadge(provider),
                ],
              ),
              
              // Points
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.stars, color: Colors.amber, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${provider.user.points} pts',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Barre de progression compacte
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                // Icône niveau actuel
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.emoji_events, color: Colors.amber, size: 14),
                ),
                const SizedBox(width: 8),
                
                // Barre de progression
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Niveau $niveauReel',
                            style: const TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                          Text(
                            '$pointsActuels/$seuilProchain',
                            style: const TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: progression,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                          minHeight: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Badge de statut (inscrit/abonné) - Version plus compacte
  Widget _buildStatusBadge(GameProvider provider) {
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
            Icon(Icons.workspace_premium, color: Colors.white, size: 10),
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
            Icon(Icons.person, color: Colors.white, size: 10),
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

  // Contenu défilable
  Widget _buildScrollableContent(BuildContext context, GameProvider provider) {
    final meilleurScore = provider.meilleurScore;
    
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Logo ou image principale
        Center(child: _buildMainImage()),
        
        const SizedBox(height: 20),
        
        // Carte des statistiques rapides
        _buildStatsCard(provider, meilleurScore),
        
        const SizedBox(height: 25),
        
        // Boutons principaux
        _buildMenuButtons(context),
        
        const SizedBox(height: 25),
        
        // Section abonnement (si non abonné)
        if (!provider.user.estAbonne)
          _buildSubscriptionCard(provider),
        
        // Section retrait (si solde >= 300)
        if (provider.wallet.balance >= 300)
          _buildRetraitCard(context),
        
        // Espace supplémentaire en bas
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildMainImage() {
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF008751), Color(0xFFFCD116), Color(0xFFE8112D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            spreadRadius: 3,
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: const Center(
        child: Text(
          '🇧🇯',
          style: TextStyle(fontSize: 60),
        ),
      ),
    ).animate().shimmer(duration: 2000.ms);
  }

  Widget _buildStatsCard(GameProvider provider, Score? meilleurScore) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.stars,
            value: '${provider.user.points}',
            label: 'Points',
            color: Colors.amber,
          ),
          _buildStatItem(
            icon: Icons.emoji_events,
            value: meilleurScore != null ? '${meilleurScore.points}' : '0',
            label: 'Record',
            color: Colors.orange,
          ),
          _buildStatItem(
            icon: Icons.trending_up,
            value: '${provider.user.partiesJouees}',
            label: 'Parties',
            color: Colors.lightBlue,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuButtons(BuildContext context) {
    return Column(
      children: [
        AnimatedButton(
          text: 'JOUER',
          icon: Icons.play_arrow,
          onPressed: (context) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NiveauScreen()),
            );
          },
          color: Colors.white,
          textColor: Colors.deepOrange,
        ),
        const SizedBox(height: 12),
        AnimatedButton(
          text: 'CLASSEMENT',
          icon: Icons.leaderboard,
          onPressed: (context) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ClassementScreen()),
            );
          },
          color: Colors.amber,
          textColor: Colors.white,
        ),
      ],
    );
  }

  Widget _buildSubscriptionCard(GameProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.amber.withOpacity(0.15),
            Colors.orange.withOpacity(0.15),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.workspace_premium, color: Colors.amber, size: 20),
              const SizedBox(width: 6),
              const Text(
                'PREMIUM',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Gains x1.25 • Tous les niveaux • Stats avancées',
            style: TextStyle(color: Colors.white70, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              provider.abonner();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text(
              'S\'ABONNER',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetraitCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green.withOpacity(0.15),
            Colors.teal.withOpacity(0.15),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.green.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.monetization_on, color: Colors.green, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Retrait disponible',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${Provider.of<GameProvider>(context).wallet.balance} F à retirer',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RetraitScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text(
              'RETIRER',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

// Version corrigée d'AnimatedButton
class AnimatedButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final Function(BuildContext) onPressed;
  final Color color;
  final Color textColor;

  const AnimatedButton({
    super.key,
    required this.text,
    required this.icon,
    required this.onPressed,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onPressed(context),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.5),
              blurRadius: 10,
              spreadRadius: 1,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 20),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ).animate().scale(
      duration: 200.ms,
      curve: Curves.easeInOut,
    );
  }
}