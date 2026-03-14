import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import 'package:provider/provider.dart';
import 'package:benin_quiz/models/question.dart';
import 'package:benin_quiz/providers/game_provider.dart';
import 'package:benin_quiz/widgets/feedback_widget.dart';
import 'package:benin_quiz/screens/result_screen.dart';
import 'package:benin_quiz/screens/abonnement_screen.dart';
import 'package:benin_quiz/screens/inscription_screen.dart';
import 'package:benin_quiz/screens/retrait_screen.dart';

class QuizScreen extends StatefulWidget {
  final int niveau;

  const QuizScreen({super.key, required this.niveau});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question> questions = [];
  int currentQuestionIndex = 0;
  int? selectedOption;
  bool hasAnswered = false;
  bool isCorrect = false;
  late ConfettiController _confettiController;
  final ScrollController _scrollController = ScrollController();
  
  Timer? _timer;
  int _secondsRemaining = 30;
  static const int _maxSeconds = 30;
  
  final Set<int> _questionsRepondues = {};
  
  bool _isLoading = true;
  
  int _bonnesReponses = 0;
  int _totalPointsGagnes = 0;
  
  DateTime? _debutQuestion;
  List<double> _tempsReponses = [];
  
  final Map<int, bool> _resultatsQuestions = {};
  
  final Set<int> _questionsReussies = {};

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 1));
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadQuestions();
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _scrollController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _loadQuestions() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    
    if (!gameProvider.user.peutJouerNiveau(widget.niveau)) {
      _redirectToRequiredScreen(gameProvider);
      return;
    }
    
    setState(() {
      questions = gameProvider.getQuestionsPourNiveau(widget.niveau);
      _isLoading = false;
    });
    
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Aucune question pour le niveau ${widget.niveau}'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    questions.shuffle();
    
    _questionsRepondues.clear();
    _questionsReussies.clear();
    _resultatsQuestions.clear();
    _bonnesReponses = 0;
    _totalPointsGagnes = 0;
    _tempsReponses.clear();
    
    for (var question in questions) {
      if (gameProvider.hasAnsweredQuestion(widget.niveau, question.id)) {
        _questionsRepondues.add(question.id);
      }
      if (gameProvider.user.questionsReussies[widget.niveau]?.contains(question.id) ?? false) {
        _questionsReussies.add(question.id);
      }
    }
    
    _debutQuestion = DateTime.now();
    _startTimer();
  }

  void _redirectToRequiredScreen(GameProvider provider) {
    if (widget.niveau == 2 && !provider.user.estInscrit) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const InscriptionScreen()),
      );
    } else if (widget.niveau > 2 && !provider.user.estAbonne) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AbonnementScreen()),
      );
    } else {
      Navigator.pop(context);
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!hasAnswered && mounted) {
        setState(() {
          if (_secondsRemaining > 0) {
            _secondsRemaining--;
          } else {
            _handleTimeout();
          }
        });
      }
    });
  }

  void _handleTimeout() {
    if (!hasAnswered && mounted) {
      final tempsEcoule = DateTime.now().difference(_debutQuestion!).inMilliseconds / 1000;
      _tempsReponses.add(tempsEcoule);
      
      setState(() {
        hasAnswered = true;
        isCorrect = false;
        selectedOption = -1;
      });
      
      final question = questions[currentQuestionIndex];
      _resultatsQuestions[question.id] = false;
      
      _traiterReponse(question, false);
      
      _timer?.cancel();
    }
  }

  void _traiterReponse(Question question, bool estCorrect) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    
    final bool premiereTentative = !gameProvider.hasAnsweredQuestion(
      widget.niveau, 
      question.id
    );
    
    final bool dejaReussie = _questionsReussies.contains(question.id);
    
    if (estCorrect) {
      _bonnesReponses++;
      
      if (!dejaReussie) {
        _totalPointsGagnes += question.points;
        
        final bool questionRatee = gameProvider.user.questionsRatees[widget.niveau]?.contains(question.id) ?? false;
        
        if (premiereTentative && !questionRatee) {
          gameProvider.traiterReponse(
            widget.niveau,
            question,
            true,
            true,
          );
        } else {
          gameProvider.traiterReponse(
            widget.niveau,
            question,
            true,
            false,
          );
        }
        
        _questionsReussies.add(question.id);
      }
    } else {
      gameProvider.traiterReponse(
        widget.niveau,
        question,
        false,
        premiereTentative,
      );
    }
  }

  void _checkAnswer(int optionIndex) {
    if (hasAnswered || questions.isEmpty) return;
    
    final question = questions[currentQuestionIndex];
    
    final tempsReponse = DateTime.now().difference(_debutQuestion!).inMilliseconds / 1000;
    _tempsReponses.add(tempsReponse);
    
    if (_questionsRepondues.contains(question.id)) {
      setState(() {
        selectedOption = optionIndex;
        hasAnswered = true;
        isCorrect = optionIndex == question.correctOptionIndex;
      });
      
      _resultatsQuestions[question.id] = isCorrect;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Question déjà répondue (pas de points)'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
      
      _timer?.cancel();
      return;
    }

    setState(() {
      selectedOption = optionIndex;
      hasAnswered = true;
      isCorrect = optionIndex == question.correctOptionIndex;
    });

    _resultatsQuestions[question.id] = isCorrect;

    if (isCorrect) {
      _confettiController.play();
      _traiterReponse(question, true);
    } else {
      _traiterReponse(question, false);
    }
    
    _timer?.cancel();
  }

  void _nextQuestion() {
    if (questions.isEmpty) return;
    
    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        selectedOption = null;
        hasAnswered = false;
        _secondsRemaining = _maxSeconds;
        _debutQuestion = DateTime.now();
      });
      
      _timer?.cancel();
      _startTimer();
      
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _showResults();
    }
  }

  void _showResults() {
    _timer?.cancel();
    if (questions.isNotEmpty) {
      double tempsMoyen = 0;
      if (_tempsReponses.isNotEmpty) {
        tempsMoyen = _tempsReponses.reduce((a, b) => a + b) / _tempsReponses.length;
      }
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            niveau: widget.niveau,
            questions: questions,
            bonnesReponses: _bonnesReponses,
            totalPoints: _totalPointsGagnes,
            tempsMoyen: tempsMoyen,
          ),
        ),
      );
    }
  }

  void _navigateToRetrait() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RetraitScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    
    if (_isLoading) {
      return _buildLoadingScreen();
    }

    if (questions.isEmpty) {
      return _buildEmptyScreen();
    }

    final question = questions[currentQuestionIndex];
    final bool dejaRepondue = _questionsRepondues.contains(question.id);
    final bool dejaReussie = _questionsReussies.contains(question.id);
    final bool estPremium = gameProvider.user.estAbonne;
    final bool estRatee = gameProvider.user.questionsRatees[widget.niveau]?.contains(question.id) ?? false;
    
    final int gainPotentiel = (!dejaReussie && !estRatee) 
        ? (estPremium ? (question.isTrueFalse ? 8 : 10) : (question.isTrueFalse ? 7 : 8))
        : 0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 52,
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
        
        // SOLUTION RADICALE - TOUT DANS TITLE
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Niveau
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'N${widget.niveau}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(width: 12),
            
            // Timer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _secondsRemaining < 10 
                    ? Colors.red.withOpacity(0.2)
                    : Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.timer,
                    color: _secondsRemaining < 10 ? Colors.red : Colors.white,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_secondsRemaining}',
                    style: TextStyle(
                      color: _secondsRemaining < 10 ? Colors.red : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(width: 8),
            
            // Argent
            GestureDetector(
              onTap: _navigateToRetrait,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.green.shade700.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on, color: Colors.green, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${gameProvider.wallet.balance}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(width: 8),
            
            // Points
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.stars, color: Colors.amber, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '${gameProvider.user.points}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        
        // Bouton retour à gauche
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
          onPressed: () {
            _timer?.cancel();
            Navigator.pop(context);
          },
        ),
        
        // Rien à droite
        //actions: const [SizedBox(width: 48)],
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
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                particleDrag: 0.05,
                emissionFrequency: 0.05,
                numberOfParticles: 15,
                gravity: 0.1,
                colors: const [
                  Colors.green,
                  Colors.blue,
                  Colors.pink,
                  Colors.orange,
                  Colors.purple,
                ],
              ),
            ),
            
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                value: _secondsRemaining / _maxSeconds,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _secondsRemaining < 10 ? Colors.red : Colors.green,
                ),
                minHeight: 2,
              ),
            ),
            
            SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  
                  LinearProgressIndicator(
                    value: (currentQuestionIndex + 1) / questions.length,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.deepOrange.shade400,
                    ),
                    minHeight: 4,
                  ),
                  
                  const SizedBox(height: 6),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Q${currentQuestionIndex + 1}/${questions.length}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.deepOrange,
                        ),
                      ),
                      
                      if (gainPotentiel > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.monetization_on, color: Colors.green, size: 11),
                              const SizedBox(width: 2),
                              Text(
                                '+$gainPotentiel',
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  
                  const SizedBox(height: 10),
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.deepOrange.shade50,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.stars, color: Colors.amber, size: 14),
                        const SizedBox(width: 2),
                        Text(
                          '$_bonnesReponses/${currentQuestionIndex + (hasAnswered ? 1 : 0)}',
                          style: TextStyle(
                            color: Colors.deepOrange.shade700,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  if (dejaRepondue && !hasAnswered)
                    _buildSmallBadge('Déjà répondue (0 pt)', Colors.orange),
                  
                  if (dejaReussie && !hasAnswered)
                    _buildSmallBadge('Déjà réussie', Colors.purple),
                  
                  if (estRatee && !dejaReussie && !hasAnswered)
                    _buildSmallBadge('RÉVISION', Colors.blue),
                  
                  const SizedBox(height: 8),
                  
                  if (question.imagePath != null)
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        image: DecorationImage(
                          image: AssetImage(question.imagePath!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ).animate().fadeIn().scale(),
                  
                  const SizedBox(height: 12),
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.deepOrange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.deepOrange.shade200),
                    ),
                    child: Text(
                      question.categorie,
                      style: TextStyle(
                        color: Colors.deepOrange.shade800,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Text(
                      question.text,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ).animate().fadeIn().slideY(begin: 0.2, end: 0),
                  
                  const SizedBox(height: 15),
                  
                  ...question.options.asMap().entries.map((entry) {
                    int idx = entry.key;
                    String option = entry.value;
                    
                    return _buildOption(option, idx, question);
                  }).toList(),
                  
                  const SizedBox(height: 12),
                  
                  if (hasAnswered) ...[
                    FeedbackWidget(
                      isCorrect: isCorrect,
                      message: selectedOption == -1
                          ? 'Temps écoulé ! Réponse : ${question.options[question.correctOptionIndex]}'
                          : (isCorrect 
                              ? 'Bravo ! ${question.explication}'
                              : 'Dommage ! ${question.explication}'),
                    ),
                    const SizedBox(height: 8),
                    
                    if (isCorrect) ...[
                      if (!dejaReussie && !estRatee) ...[
                        _buildSmallGainBadge('+$gainPotentiel F • +${question.points} pts', Colors.green),
                      ] else if (estRatee && !dejaReussie) ...[
                        _buildSmallGainBadge('+${question.points} pts (révision)', Colors.blue),
                      ] else ...[
                        const SizedBox(),
                      ],
                    ],
                    
                    if (!isCorrect && estPremium && !dejaRepondue)
                      _buildSmallGainBadge('-1 F', Colors.red),
                    
                    const SizedBox(height: 8),
                    
                    ElevatedButton(
                      onPressed: _nextQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 40),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        currentQuestionIndex < questions.length - 1
                            ? 'SUIVANT'
                            : 'RÉSULTATS',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 15),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 9,
        ),
      ),
    );
  }

  Widget _buildSmallGainBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            color == Colors.green ? Icons.monetization_on : 
            color == Colors.blue ? Icons.stars : Icons.monetization_on,
            color: color, 
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      appBar: AppBar(
        title: Text('N${widget.niveau}'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 50,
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
      body: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildEmptyScreen() {
    return Scaffold(
      appBar: AppBar(
        title: Text('N${widget.niveau}'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 50,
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
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 50, color: Colors.red),
            const SizedBox(height: 12),
            Text('Aucune question pour le niveau ${widget.niveau}'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retour'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(String option, int index, Question question) {
    final bool dejaRepondue = _questionsRepondues.contains(question.id);
    final bool dejaReussie = _questionsReussies.contains(question.id);
    
    Color backgroundColor = Colors.white;
    Color textColor = Colors.black87;
    Color borderColor = Colors.grey.shade300;
    
    if (hasAnswered) {
      if (index == question.correctOptionIndex) {
        backgroundColor = Colors.green.shade50;
        textColor = Colors.green.shade900;
        borderColor = Colors.green;
      } else if (selectedOption == index && index != question.correctOptionIndex) {
        backgroundColor = Colors.red.shade50;
        textColor = Colors.red.shade900;
        borderColor = Colors.red;
      }
    } else if (selectedOption == index) {
      backgroundColor = Colors.blue.shade50;
      textColor = Colors.blue.shade900;
      borderColor = Colors.blue;
    }
    
    final bool isDisabled = dejaRepondue && !hasAnswered;
    if (isDisabled) {
      backgroundColor = Colors.grey.shade200;
      textColor = Colors.grey.shade600;
      borderColor = Colors.grey.shade400;
    }
    
    return GestureDetector(
      onTap: (hasAnswered || isDisabled || questions.isEmpty) ? null : () => _checkAnswer(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.05),
              blurRadius: 2,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDisabled
                    ? Colors.grey.shade400
                    : (selectedOption == index && !hasAnswered
                        ? Colors.blue
                        : (hasAnswered && index == question.correctOptionIndex
                            ? Colors.green
                            : Colors.grey.shade200)),
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + index),
                  style: TextStyle(
                    color: isDisabled
                        ? Colors.white
                        : (selectedOption == index && !hasAnswered
                            ? Colors.white
                            : (hasAnswered && index == question.correctOptionIndex
                                ? Colors.white
                                : Colors.black54)),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 13,
                  color: textColor,
                  fontWeight: selectedOption == index ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
            if (hasAnswered && index == question.correctOptionIndex)
              const Icon(Icons.check_circle, color: Colors.green, size: 18),
            if (hasAnswered && selectedOption == index && index != question.correctOptionIndex)
              const Icon(Icons.cancel, color: Colors.red, size: 18),
            if (isDisabled)
              const Icon(Icons.lock, color: Colors.grey, size: 16),
            if (dejaReussie && !hasAnswered)
              const Icon(Icons.check_circle, color: Colors.purple, size: 16),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (30 * index).ms);
  }
}