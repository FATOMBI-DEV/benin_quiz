import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:benin_quiz/providers/game_provider.dart';
import 'package:benin_quiz/models/score.dart';
import 'package:benin_quiz/models/wallet.dart';
import 'package:intl/intl.dart';

class ClassementScreen extends StatefulWidget {
  const ClassementScreen({super.key});

  @override
  State<ClassementScreen> createState() => _ClassementScreenState();
}

class _ClassementScreenState extends State<ClassementScreen> {
  String _typeClassement = 'meilleurs';
  String _filtreTemporel = 'tout';
  
  final ScrollController _scrollController = ScrollController();

  // Fonction pour calculer le niveau selon les points (POUR L'EN-TÊTE UNIQUEMENT)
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

  // Fonction pour obtenir le seuil du niveau suivant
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('MON CLASSEMENT'),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white),
            onPressed: _showInfoDialog,
          ),
        ],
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
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.only(bottom: 30),
          child: Column(
            children: [
              _buildHeaderStats(),
              const SizedBox(height: 16),
              _buildTabBar(),
              if (_typeClassement != 'niveaux' && _typeClassement != 'transactions') 
                _buildTimeFilter(),
              _buildClassementContent(),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // En-tête avec statistiques rapides
  Widget _buildHeaderStats() {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final meilleurScore = gameProvider.meilleurScore;
        final stats = gameProvider.getStatistics();
        final wallet = gameProvider.wallet;
        
        // Calcul du niveau réel basé sur les points (POUR L'EN-TÊTE UNIQUEMENT)
        final int niveauReel = _calculerNiveauSelonPoints(gameProvider.user.points);
        final int pointsActuels = gameProvider.user.points;
        final int seuilProchain = _getSeuilProchainNiveau(niveauReel);
        final int pointsRestants = seuilProchain - pointsActuels;
        
        final totalGains = wallet.transactions
            .where((t) => t.type == 'gain')
            .fold(0, (sum, t) => sum + t.montant);
        
        final totalRetraits = wallet.transactions
            .where((t) => t.type == 'retrait')
            .fold(0, (sum, t) => sum + t.montant.abs());
        
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.deepOrange.shade400,
                Colors.orange.shade400,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.deepOrange.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: Colors.orange.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              // Stats jeu
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildHeaderStatItem(
                    icon: Icons.emoji_events,
                    value: '${gameProvider.user.points}',
                    label: 'Points',
                    color: Colors.amber,
                  ),
                  _buildHeaderStatItem(
                    icon: Icons.stairs,
                    value: '$niveauReel',
                    label: 'Niveau',
                    color: Colors.lightBlue,
                  ),
                  _buildHeaderStatItem(
                    icon: Icons.sports_score,
                    value: '${gameProvider.user.partiesJouees}',
                    label: 'Parties',
                    color: Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Barre de progression vers le prochain niveau
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Niveau $niveauReel',
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                        Text(
                          '$pointsActuels / $seuilProchain pts',
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                        Text(
                          'Niveau ${niveauReel + 1}',
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: pointsActuels / seuilProchain,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                        minHeight: 6,
                      ),
                    ),
                    if (pointsRestants > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '$pointsRestants points pour le niveau ${niveauReel + 1}',
                          style: const TextStyle(color: Colors.white70, fontSize: 10),
                        ),
                      ),
                  ],
                ),
              ),
              
              const Divider(color: Colors.white30),
              const SizedBox(height: 15),
              
              // Stats performance
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildHeaderStatItem(
                    icon: Icons.military_tech,
                    value: meilleurScore != null ? '${meilleurScore.points}' : '0',
                    label: 'Record',
                    color: Colors.amber,
                  ),
                  _buildHeaderStatItem(
                    icon: Icons.trending_up,
                    value: stats['tauxReussite'],
                    label: 'Réussite',
                    color: Colors.purple,
                  ),
                  _buildHeaderStatItem(
                    icon: Icons.timer,
                    value: '${gameProvider.victoiresConsecutives}',
                    label: '🔥 Série',
                    color: Colors.red,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              const Divider(color: Colors.white30),
              const SizedBox(height: 15),
              
              // Stats finances
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildHeaderStatItem(
                    icon: Icons.account_balance_wallet,
                    value: '${wallet.balance}',
                    label: 'Solde',
                    color: Colors.green,
                  ),
                  _buildHeaderStatItem(
                    icon: Icons.arrow_upward,
                    value: '$totalGains',
                    label: 'Gagné',
                    color: Colors.lightGreen,
                  ),
                  _buildHeaderStatItem(
                    icon: Icons.arrow_downward,
                    value: '$totalRetraits',
                    label: 'Retiré',
                    color: Colors.orange,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  // Barre d'onglets
  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        children: [
          _buildTabItem('🏆 Meilleurs', 'meilleurs', 0),
          _buildTabItem('📅 Récents', 'recent', 1),
          _buildTabItem('📊 Niveaux', 'niveaux', 2),
          _buildTabItem('💰 Portefeuille', 'transactions', 3),
        ],
      ),
    );
  }

  Widget _buildTabItem(String label, String value, int index) {
    final isSelected = _typeClassement == value;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _typeClassement = value;
          });
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.deepOrange : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade600,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }

  // Filtre temporel
  Widget _buildTimeFilter() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.deepOrange.shade200),
            ),
            child: DropdownButton<String>(
              value: _filtreTemporel,
              icon: const Icon(Icons.arrow_drop_down, color: Colors.deepOrange),
              elevation: 16,
              style: TextStyle(color: Colors.deepOrange.shade700, fontSize: 13),
              underline: const SizedBox(),
              onChanged: (String? newValue) {
                setState(() {
                  _filtreTemporel = newValue!;
                });
              },
              items: const [
                DropdownMenuItem(value: 'tout', child: Text('Tout temps')),
                DropdownMenuItem(value: 'semaine', child: Text('Cette semaine')),
                DropdownMenuItem(value: 'mois', child: Text('Ce mois')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Contenu du classement
  Widget _buildClassementContent() {
    switch (_typeClassement) {
      case 'meilleurs':
        return _buildMeilleursScores();
      case 'recent':
        return _buildScoresRecents();
      case 'niveaux':
        return _buildProgressionNiveaux();
      case 'transactions':
        return _buildHistoriqueTransactions();
      default:
        return _buildMeilleursScores();
    }
  }

  // Classement des meilleurs scores
  Widget _buildMeilleursScores() {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final meilleursScores = gameProvider.meilleursScores;
        
        if (meilleursScores.isEmpty) {
          return _buildEmptyState(
            icon: Icons.emoji_events_outlined,
            message: 'Aucune partie jouée',
            subMessage: 'Joue une partie pour voir tes meilleurs scores !',
          );
        }
        
        final scoresFiltres = _filtrerScoresParPeriode(meilleursScores);
        
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '🏆 TES MEILLEURS SCORES',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: scoresFiltres.length,
                itemBuilder: (context, index) {
                  final score = scoresFiltres[index];
                  final isRecord = index == 0;
                  
                  return _buildScoreCard(
                    score: score,
                    position: index + 1,
                    isRecord: isRecord,
                    showDate: true,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Scores récents
  Widget _buildScoresRecents() {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final scoresRecents = gameProvider.historiqueScores.reversed.toList();
        
        if (scoresRecents.isEmpty) {
          return _buildEmptyState(
            icon: Icons.history_outlined,
            message: 'Aucun historique',
            subMessage: 'Joue une partie pour voir ton historique !',
          );
        }
        
        final scoresFiltres = _filtrerScoresParPeriode(scoresRecents);
        
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '📅 DERNIÈRES PARTIES',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: scoresFiltres.length,
                itemBuilder: (context, index) {
                  final score = scoresFiltres[index];
                  
                  return _buildScoreCard(
                    score: score,
                    position: index + 1,
                    isRecord: false,
                    showDate: true,
                    showTime: true,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Progression par niveau
  Widget _buildProgressionNiveaux() {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final scoresParNiveau = gameProvider.scoresParNiveau;
        final meilleurScoreParNiveau = gameProvider.meilleurScoreParNiveau;
        
        if (scoresParNiveau.isEmpty) {
          return _buildEmptyState(
            icon: Icons.analytics_outlined,
            message: 'Aucune donnée',
            subMessage: 'Joue différents niveaux pour voir ta progression !',
          );
        }
        
        final niveaux = scoresParNiveau.keys.toList()..sort();
        
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '📊 PROGRESSION PAR NIVEAU',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: niveaux.length,
                itemBuilder: (context, index) {
                  final niveau = niveaux[index];
                  final scores = scoresParNiveau[niveau]!;
                  final meilleurScore = meilleurScoreParNiveau[niveau] ?? 0;
                  
                  final moyenne = scores.map((s) => s.points).reduce((a, b) => a + b) / scores.length;
                  final nbParties = scores.length;
                  final tauxMoyen = scores.map((s) => s.tauxReussite).reduce((a, b) => a + b) / nbParties;
                  
                  return _buildNiveauProgressionCard(
                    niveau: niveau,
                    meilleurScore: meilleurScore,
                    moyenne: moyenne.toInt(),
                    nbParties: nbParties,
                    tauxReussite: tauxMoyen,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Historique des transactions
  Widget _buildHistoriqueTransactions() {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final transactions = gameProvider.wallet.transactions.reversed.toList();
        
        if (transactions.isEmpty) {
          return _buildEmptyState(
            icon: Icons.account_balance_wallet_outlined,
            message: 'Aucune transaction',
            subMessage: 'Joue des parties pour gagner de l\'argent !',
          );
        }
        
        final totalGains = transactions
            .where((t) => t.type == 'gain')
            .fold(0, (sum, t) => sum + t.montant);
        
        final totalRetraits = transactions
            .where((t) => t.type == 'retrait')
            .fold(0, (sum, t) => sum + t.montant.abs());
        
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Résumé des finances
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 5,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildFinanceSummary(
                      icon: Icons.arrow_upward,
                      color: Colors.green,
                      value: '+$totalGains F',
                      label: 'Gagné',
                    ),
                    Container(
                      height: 30,
                      width: 1,
                      color: Colors.grey.shade300,
                    ),
                    _buildFinanceSummary(
                      icon: Icons.arrow_downward,
                      color: Colors.red,
                      value: '-$totalRetraits F',
                      label: 'Retiré',
                    ),
                    Container(
                      height: 30,
                      width: 1,
                      color: Colors.grey.shade300,
                    ),
                    _buildFinanceSummary(
                      icon: Icons.account_balance_wallet,
                      color: Colors.orange,
                      value: '${gameProvider.wallet.balance} F',
                      label: 'Solde',
                    ),
                  ],
                ),
              ),
              
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '💰 HISTORIQUE DES TRANSACTIONS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final transaction = transactions[index];
                  return _buildTransactionCard(transaction, index + 1);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFinanceSummary({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionCard(Transaction transaction, int index) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    
    IconData icon;
    Color color;
    String typeText;
    
    switch (transaction.type) {
      case 'gain':
        icon = Icons.add_circle;
        color = Colors.green;
        typeText = 'Gain';
        break;
      case 'penalite':
        icon = Icons.remove_circle;
        color = Colors.red;
        typeText = 'Pénalité';
        break;
      case 'retrait':
        icon = Icons.swap_horiz;
        color = Colors.blue;
        typeText = 'Retrait';
        break;
      default:
        icon = Icons.help;
        color = Colors.grey;
        typeText = 'Autre';
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 3,
            spreadRadius: 1,
          ),
        ],
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      typeText,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (transaction.operateur != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          transaction.operateur!,
                          style: TextStyle(
                            fontSize: 8,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  transaction.raison ?? transaction.telephone ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  dateFormat.format(transaction.date),
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${transaction.montant > 0 ? '+' : ''}${transaction.montant} F',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: transaction.montant > 0 ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (30 * index).ms).slideX();
  }

  Widget _buildScoreCard({
    required Score score,
    required int position,
    required bool isRecord,
    bool showDate = false,
    bool showTime = false,
  }) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final timeFormat = DateFormat('HH:mm');
    
    Color positionColor;
    String positionIcon;
    
    if (position == 1) {
      positionColor = Colors.amber;
      positionIcon = '🥇';
    } else if (position == 2) {
      positionColor = Colors.grey.shade400;
      positionIcon = '🥈';
    } else if (position == 3) {
      positionColor = Colors.brown.shade300;
      positionIcon = '🥉';
    } else {
      positionColor = Colors.grey.shade200;
      positionIcon = '#$position';
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isRecord ? Colors.amber.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
        border: isRecord ? Border.all(color: Colors.amber, width: 2) : null,
      ),
      child: Stack(
        children: [
          if (isRecord)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'RECORD 🏆',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: positionColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: position <= 3 ? positionColor : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: Center(
                child: position <= 3
                    ? Text(
                        positionIcon,
                        style: const TextStyle(fontSize: 24),
                      )
                    : Text(
                        positionIcon,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${score.points} pts',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isRecord ? Colors.amber.shade800 : Colors.deepOrange,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: score.aGagne ? Colors.green.shade100 : Colors.red.shade100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              score.aGagne ? 'VICTOIRE' : 'DÉFAITE',
                              style: TextStyle(
                                fontSize: 10,
                                color: score.aGagne ? Colors.green.shade900 : Colors.red.shade900,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // ✅ CORRIGÉ : On affiche le niveau de la PARTIE (score.niveau)
                      Text(
                        'Niveau ${score.niveau} • ${score.bonnesReponses}/${score.totalQuestions} (${score.tauxReussite.toStringAsFixed(0)}%)',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      if (showDate || showTime) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            if (showDate) ...[
                              Icon(Icons.calendar_today, size: 12, color: Colors.grey.shade500),
                              const SizedBox(width: 4),
                              Text(
                                dateFormat.format(score.date),
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                              ),
                            ],
                            if (showDate && showTime) const SizedBox(width: 8),
                            if (showTime) ...[
                              Icon(Icons.access_time, size: 12, color: Colors.grey.shade500),
                              const SizedBox(width: 4),
                              Text(
                                timeFormat.format(score.date),
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (score.tempsMoyen > 0)
                  Column(
                    children: [
                      Icon(Icons.speed, size: 20, color: _getTempsCouleur(score.tempsMoyen)),
                      const SizedBox(height: 2),
                      Text(
                        '${score.tempsMoyen.toStringAsFixed(1)}s',
                        style: TextStyle(
                          fontSize: 12,
                          color: _getTempsCouleur(score.tempsMoyen),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (50 * position).ms).slideX();
  }

  Widget _buildNiveauProgressionCard({
    required int niveau,
    required int meilleurScore,
    required int moyenne,
    required int nbParties,
    required double tauxReussite,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
        border: Border.all(
          color: Colors.deepOrange.shade200,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.deepOrange.shade400,
                      Colors.orange.shade400,
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepOrange.withOpacity(0.3),
                      blurRadius: 5,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '$niveau',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Niveau $niveau',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$nbParties partie${nbParties > 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '🏆 $meilleurScore',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade800,
                    ),
                  ),
                  Text(
                    '📊 $moyenne moy.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Taux de réussite',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 2),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: tauxReussite / 100,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getTauxCouleur(tauxReussite),
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '${tauxReussite.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _getTauxCouleur(tauxReussite),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
    required String subMessage,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 60,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              subMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Jouer maintenant'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('À propos du classement'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow(
                icon: Icons.emoji_events,
                color: Colors.amber,
                text: '🏆 Meilleurs scores : tes meilleures performances',
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                icon: Icons.history,
                color: Colors.blue,
                text: '📅 Récents : tes dernières parties',
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                icon: Icons.analytics,
                color: Colors.purple,
                text: '📊 Niveaux : ta progression par niveau',
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                icon: Icons.account_balance_wallet,
                color: Colors.green,
                text: '💰 Portefeuille : historique des gains/retraits',
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                icon: Icons.timer,
                color: Colors.green,
                text: '⏱️ Temps de réponse : plus c\'est vert, plus c\'est rapide',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Compris'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoRow({required IconData icon, required Color color, required String text}) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
      ],
    );
  }

  List<Score> _filtrerScoresParPeriode(List<Score> scores) {
    if (_filtreTemporel == 'tout') return scores;
    
    final now = DateTime.now();
    final DateTime limite;
    
    if (_filtreTemporel == 'semaine') {
      limite = now.subtract(const Duration(days: 7));
    } else if (_filtreTemporel == 'mois') {
      limite = now.subtract(const Duration(days: 30));
    } else {
      return scores;
    }
    
    return scores.where((score) => score.date.isAfter(limite)).toList();
  }

  Color _getTempsCouleur(double temps) {
    if (temps < 10) return Colors.green;
    if (temps < 20) return Colors.orange;
    return Colors.red;
  }

  Color _getTauxCouleur(double taux) {
    if (taux >= 80) return Colors.green;
    if (taux >= 50) return Colors.orange;
    return Colors.red;
  }
}