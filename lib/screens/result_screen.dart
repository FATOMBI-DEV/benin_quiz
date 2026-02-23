import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import 'package:provider/provider.dart';
import 'package:benin_quiz/models/question.dart';
import 'package:benin_quiz/providers/game_provider.dart';
import 'package:benin_quiz/screens/home_screen.dart';
import 'package:benin_quiz/screens/quiz_screen.dart';

class ResultScreen extends StatefulWidget {
  final int niveau;
  final List<Question> questions;
  final int bonnesReponses;
  final int totalPoints;
  final double tempsMoyen;

  const ResultScreen({
    super.key,
    required this.niveau,
    required this.questions,
    required this.bonnesReponses,
    required this.totalPoints,
    required this.tempsMoyen,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late ConfettiController _confettiController;
  late int _correctAnswers;
  late int _totalPoints;
  late bool _aGagne;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _calculerResultats();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _calculerResultats() {
    _correctAnswers = widget.bonnesReponses;
    _totalPoints = widget.totalPoints;
    _aGagne = _correctAnswers >= (widget.questions.length / 2);
    
    if (_aGagne) {
      _confettiController.play();
    }
    
    _sauvegarderScore();
  }

  void _sauvegarderScore() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    
    // ✅ CORRIGÉ : Ajout du paramètre niveauJoue
    gameProvider.terminerPartie(
      aGagne: _aGagne,
      pointsGagnes: _totalPoints,
      bonnesReponses: _correctAnswers,
      totalQuestions: widget.questions.length,
      tempsMoyen: widget.tempsMoyen,
      niveauJoue: widget.niveau,  // 🔥 Passage du niveau joué
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _aGagne
                  ? [Colors.green.shade400, Colors.blue.shade400]
                  : [Colors.orange.shade400, Colors.red.shade400],
            ),
          ),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _aGagne ? Icons.emoji_events : Icons.replay,
                color: Colors.white,
                size: 24,
              ),
            ),
            Text(
              _aGagne ? 'VICTOIRE !' : 'DÉFAITE',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.stars,
                    color: _aGagne ? Colors.amber : Colors.grey,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$_totalPoints',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              particleDrag: 0.05,
              emissionFrequency: 0.05,
              numberOfParticles: 30,
              gravity: 0.1,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.amber,
              ],
            ),
          ),
          
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _aGagne
                    ? [Colors.green.shade400, Colors.blue.shade400]
                    : [Colors.orange.shade400, Colors.red.shade400],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      _aGagne ? 'FÉLICITATIONS !' : 'ESSAYEZ ENCORE',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ).animate().fadeIn().scale(),
                    
                    const SizedBox(height: 20),
                    
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _aGagne ? Icons.emoji_events : Icons.replay,
                        color: Colors.white,
                        size: 60,
                      ),
                    ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                    
                    const SizedBox(height: 30),
                    
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildStatRow(
                            'Niveau atteint',
                            '${widget.niveau}',
                            Icons.emoji_events,
                            Colors.amber,
                          ),
                          const Divider(),
                          _buildStatRow(
                            'Bonnes réponses',
                            '$_correctAnswers/${widget.questions.length}',
                            Icons.check_circle,
                            Colors.green,
                          ),
                          const Divider(),
                          _buildStatRow(
                            'Points gagnés',
                            '$_totalPoints',
                            Icons.stars,
                            Colors.orange,
                          ),
                          const Divider(),
                          _buildStatRow(
                            'Taux de réussite',
                            '${((_correctAnswers / widget.questions.length) * 100).toStringAsFixed(1)}%',
                            Icons.percent,
                            Colors.purple,
                          ),
                          const Divider(),
                          _buildStatRow(
                            'Temps moyen',
                            '${widget.tempsMoyen.toStringAsFixed(1)}s',
                            Icons.timer,
                            Colors.teal,
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 200.ms).slideY(),
                    
                    const SizedBox(height: 30),
                    
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Text(
                        _getMessage(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ).animate().fadeIn(delay: 400.ms),
                    
                    const SizedBox(height: 30),
                    
                    Consumer<GameProvider>(
                      builder: (context, gameProvider, child) {
                        final meilleurScore = gameProvider.meilleurScore;
                        
                        if (meilleurScore != null) {
                          final difference = _totalPoints - meilleurScore.points;
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: difference > 0 
                                  ? Colors.amber.withOpacity(0.2)
                                  : Colors.grey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: difference > 0 ? Colors.amber : Colors.grey,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  difference > 0 
                                      ? Icons.new_releases 
                                      : Icons.military_tech,
                                  color: difference > 0 ? Colors.amber : Colors.grey,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        difference > 0
                                            ? 'NOUVEAU RECORD ! 🎉'
                                            : 'Ton record personnel',
                                        style: TextStyle(
                                          color: difference > 0 
                                              ? Colors.amber.shade800
                                              : Colors.grey.shade700,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        difference > 0
                                            ? 'Tu as battu ton record de $difference pts !'
                                            : 'Record actuel: ${meilleurScore.points} pts (${meilleurScore.tauxReussite.toStringAsFixed(0)}%)',
                                        style: TextStyle(
                                          color: difference > 0 
                                              ? Colors.amber.shade600
                                              : Colors.grey.shade600,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                    
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            context,
                            'REJOUER',
                            Icons.replay,
                            Colors.white,
                            _aGagne ? Colors.green : Colors.orange,
                            () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => QuizScreen(niveau: widget.niveau),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildActionButton(
                            context,
                            'ACCUEIL',
                            Icons.home,
                            _aGagne ? Colors.green : Colors.orange,
                            Colors.white,
                            () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(builder: (context) => const HomeScreen()),
                                (route) => false,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 15),
                    
                    if (_aGagne && widget.niveau < 20)
                      SizedBox(
                        width: double.infinity,
                        child: _buildActionButton(
                          context,
                          'NIVEAU SUIVANT ${widget.niveau + 1}',
                          Icons.arrow_forward,
                          Colors.amber,
                          Colors.white,
                          () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => QuizScreen(niveau: widget.niveau + 1),
                              ),
                            );
                          },
                        ),
                      ),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getMessage() {
    double taux = _correctAnswers / widget.questions.length;
    double pourcentage = taux * 100;
    
    if (_aGagne) {
      if (pourcentage >= 90) return '🌟 Exceptionnel ! Tu es incollable sur ce niveau !';
      if (pourcentage >= 75) return '🎉 Très bon score ! Continue comme ça !';
      if (pourcentage >= 60) return '👍 Bien joué ! Tu maîtrises ce niveau.';
      return '✅ Niveau réussi ! Prêt pour le prochain défi ?';
    } else {
      if (pourcentage >= 40) return '💪 Pas loin ! Réessaie, tu y es presque !';
      if (pourcentage >= 20) return '📚 Encore un effort ! La pratique rend parfait.';
      return '🎯 C\'était difficile ? Révise et reviens plus fort !';
    }
  }

  Widget _buildStatRow(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String text,
    IconData icon,
    Color bgColor,
    Color textColor,
    VoidCallback onPressed,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 3,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}