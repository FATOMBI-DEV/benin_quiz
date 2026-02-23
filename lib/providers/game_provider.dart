import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:benin_quiz/models/user.dart';
import 'package:benin_quiz/models/question.dart';
import 'package:benin_quiz/models/score.dart';
import 'package:benin_quiz/models/wallet.dart';
import 'package:benin_quiz/data/quiz_data.dart';
import 'package:benin_quiz/utils/helpers.dart';
import 'package:benin_quiz/utils/constants.dart';

class GameProvider extends ChangeNotifier {
  late User _user;
  List<Question> _questionsDisponibles = [];
  Map<int, List<int>> _reponsesUtilisateur = {}; // niveau -> liste IDs questions répondues
  Map<int, bool> _niveauxCompletes = {}; // niveau -> complété ou non
  List<Map<String, dynamic>> _historiqueParties = [];
  
  // Historique détaillé des scores
  List<Score> _historiqueScores = [];
  
  // Wallet pour l'argent
  Wallet _wallet = Wallet();
  
  // Getters existants
  User get user => _user;
  List<Question> get questionsDisponibles => _questionsDisponibles;
  Map<int, bool> get niveauxCompletes => _niveauxCompletes;
  List<Map<String, dynamic>> get historiqueParties => _historiqueParties;
  
  // Getters pour les scores
  List<Score> get historiqueScores => List.unmodifiable(_historiqueScores);
  
  // Getter pour le wallet
  Wallet get wallet => _wallet;
  
  // Meilleurs scores triés
  List<Score> get meilleursScores {
    var scores = List<Score>.from(_historiqueScores);
    scores.sort((a, b) => b.points.compareTo(a.points));
    return scores;
  }
  
  // Meilleur score (record)
  Score? get meilleurScore {
    if (_historiqueScores.isEmpty) return null;
    return meilleursScores.first;
  }
  
  // Score moyen
  double get scoreMoyen {
    if (_historiqueScores.isEmpty) return 0;
    int total = _historiqueScores.fold(0, (sum, score) => sum + score.points);
    return total / _historiqueScores.length;
  }
  
  // Meilleur niveau atteint
  int get meilleurNiveauAtteint {
    if (_historiqueScores.isEmpty) return 1;
    return _historiqueScores.map((s) => s.niveau).reduce((a, b) => a > b ? a : b);
  }
  
  // Scores par niveau
  Map<int, List<Score>> get scoresParNiveau {
    final map = <int, List<Score>>{};
    for (var score in _historiqueScores) {
      if (!map.containsKey(score.niveau)) {
        map[score.niveau] = [];
      }
      map[score.niveau]!.add(score);
    }
    return map;
  }
  
  // Meilleur score par niveau
  Map<int, int> get meilleurScoreParNiveau {
    final map = <int, int>{};
    for (var score in _historiqueScores) {
      if (!map.containsKey(score.niveau) || score.points > map[score.niveau]!) {
        map[score.niveau] = score.points;
      }
    }
    return map;
  }
  
  // Victoires consécutives
  int get victoiresConsecutives {
    int consecutives = 0;
    for (var score in _historiqueScores) {
      if (score.aGagne) {
        consecutives++;
      } else {
        break;
      }
    }
    return consecutives;
  }
  
  // Données pour graphique de progression
  List<Map<String, dynamic>> get progressionTemporelle {
    return _historiqueScores.reversed.map((score) {
      return {
        'date': score.date,
        'points': score.points,
        'niveau': score.niveau,
      };
    }).toList();
  }
  
  // Constructeur
  GameProvider() {
    _loadUserData();
    _loadGameData();
  }
  
  // Chargement des données utilisateur
  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Charger ou créer l'utilisateur
      String userId = prefs.getString('userId') ?? 'user_${DateTime.now().millisecondsSinceEpoch}';
      String userName = prefs.getString('userName') ?? 'Joueur';
      int points = prefs.getInt('userPoints') ?? 0;
      int niveau = prefs.getInt('userNiveau') ?? 1;
      int partiesJouees = prefs.getInt('partiesJouees') ?? 0;
      int partiesGagnees = prefs.getInt('partiesGagnees') ?? 0;
      bool estAbonne = prefs.getBool('estAbonne') ?? false;
      DateTime? dateAbonnement = prefs.getString('dateAbonnement') != null 
          ? DateTime.parse(prefs.getString('dateAbonnement')!) 
          : null;
      
      // Charger le statut d'inscription
      bool estInscrit = prefs.getBool('estInscrit') ?? false;
      
      // Charger le solde du wallet
      int solde = prefs.getInt('walletBalance') ?? 0;
      
      // Charger l'historique des réponses
      String? reponsesJson = prefs.getString('reponsesUtilisateur');
      if (reponsesJson != null) {
        _reponsesUtilisateur = Map<int, List<int>>.from(
          json.decode(reponsesJson).map(
            (key, value) => MapEntry(int.parse(key), List<int>.from(value))
          )
        );
      }
      
      // Charger les questions ratées
      Map<int, List<int>> questionsRatees = {};
      String? rateesJson = prefs.getString('questionsRatees');
      if (rateesJson != null) {
        questionsRatees = Map<int, List<int>>.from(
          json.decode(rateesJson).map(
            (key, value) => MapEntry(int.parse(key), List<int>.from(value))
          )
        );
      }
      
      // Charger les questions réussies
      Map<int, List<int>> questionsReussies = {};
      String? reussiesJson = prefs.getString('questionsReussies');
      if (reussiesJson != null) {
        questionsReussies = Map<int, List<int>>.from(
          json.decode(reussiesJson).map(
            (key, value) => MapEntry(int.parse(key), List<int>.from(value))
          )
        );
      }
      
      // Charger les niveaux complétés
      String? niveauxJson = prefs.getString('niveauxCompletes');
      if (niveauxJson != null) {
        _niveauxCompletes = Map<int, bool>.from(
          json.decode(niveauxJson).map(
            (key, value) => MapEntry(int.parse(key), value as bool)
          )
        );
      }
      
      // Charger l'historique des parties (simplifié)
      String? historiqueJson = prefs.getString('historiqueParties');
      if (historiqueJson != null) {
        _historiqueParties = List<Map<String, dynamic>>.from(
          json.decode(historiqueJson).map((item) => Map<String, dynamic>.from(item))
        );
      }
      
      // Charger les scores détaillés
      String? scoresJson = prefs.getString('historiqueScores');
      if (scoresJson != null) {
        _historiqueScores = (json.decode(scoresJson) as List)
            .map((item) => Score.fromJson(item))
            .toList();
      }
      
      // Charger les transactions du wallet
      String? transactionsJson = prefs.getString('walletTransactions');
      if (transactionsJson != null) {
        List<Transaction> transactions = (json.decode(transactionsJson) as List)
            .map((item) => Transaction.fromJson(item))
            .toList();
        _wallet = Wallet(balance: solde, transactions: transactions);
      } else {
        _wallet = Wallet(balance: solde);
      }
      
      _user = User(
        id: userId,
        nom: userName,
        points: points,
        niveau: niveau,
        partiesJouees: partiesJouees,
        partiesGagnees: partiesGagnees,
        derniereConnexion: DateTime.now(),
        estAbonne: estAbonne,
        dateAbonnement: dateAbonnement,
        estInscrit: estInscrit,
        solde: solde,
        questionsRatees: questionsRatees,
        questionsReussies: questionsReussies,
      );
      
      notifyListeners();
    } catch (e) {
      debugPrint('Erreur lors du chargement des données utilisateur: $e');
      _createDefaultUser();
    }
  }
  
  // Créer un utilisateur par défaut
  void _createDefaultUser() {
    _user = User(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      nom: 'Joueur',
      points: 0,
      niveau: 1,
      partiesJouees: 0,
      partiesGagnees: 0,
      derniereConnexion: DateTime.now(),
      estAbonne: false,
      estInscrit: false,
      solde: 0,
    );
    _wallet = Wallet();
    _saveUserData();
  }
  
  // Sauvegarder les données utilisateur
  Future<void> _saveUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString('userId', _user.id);
      await prefs.setString('userName', _user.nom);
      await prefs.setInt('userPoints', _user.points);
      await prefs.setInt('userNiveau', _user.niveau);
      await prefs.setInt('partiesJouees', _user.partiesJouees);
      await prefs.setInt('partiesGagnees', _user.partiesGagnees);
      await prefs.setBool('estAbonne', _user.estAbonne);
      await prefs.setBool('estInscrit', _user.estInscrit);
      await prefs.setInt('walletBalance', _wallet.balance);
      
      if (_user.dateAbonnement != null) {
        await prefs.setString('dateAbonnement', _user.dateAbonnement!.toIso8601String());
      }
      
      // Sauvegarder les réponses utilisateur
      await prefs.setString(
        'reponsesUtilisateur', 
        json.encode(_reponsesUtilisateur.map((key, value) => MapEntry(key.toString(), value)))
      );
      
      // Sauvegarder les questions ratées
      await prefs.setString(
        'questionsRatees',
        json.encode(_user.questionsRatees.map((key, value) => MapEntry(key.toString(), value)))
      );
      
      // Sauvegarder les questions réussies
      await prefs.setString(
        'questionsReussies',
        json.encode(_user.questionsReussies.map((key, value) => MapEntry(key.toString(), value)))
      );
      
      // Sauvegarder les niveaux complétés
      await prefs.setString(
        'niveauxCompletes', 
        json.encode(_niveauxCompletes.map((key, value) => MapEntry(key.toString(), value)))
      );
      
      // Sauvegarder l'historique simplifié
      await prefs.setString('historiqueParties', json.encode(_historiqueParties));
      
      // Sauvegarder les scores détaillés
      await prefs.setString(
        'historiqueScores',
        json.encode(_historiqueScores.map((s) => s.toJson()).toList()),
      );
      
      // Sauvegarder les transactions du wallet
      await prefs.setString(
        'walletTransactions',
        json.encode(_wallet.transactions.map((t) => t.toJson()).toList()),
      );
      
    } catch (e) {
      debugPrint('Erreur lors de la sauvegarde des données: $e');
    }
  }
  
  // Charger les données du jeu
  void _loadGameData() {
    _questionsDisponibles = QuizData.questions;
  }
  
  // Gain selon le statut
  int getGainPourQuestion(Question question) {
    if (_user.estAbonne) {
      return question.isTrueFalse ? 8 : 10; // Premium: 8F V/F, 10F QCM
    } else {
      return question.isTrueFalse ? 7 : 8; // Gratuit: 7F V/F, 8F QCM
    }
  }
  
  // Traiter une réponse avec argent
  Future<void> traiterReponse(
    int niveau, 
    Question question, 
    bool estCorrect, 
    bool premiereTentative
  ) async {
    
    if (estCorrect) {
      // Marquer comme réussie
      _user.ajouterQuestionReussie(niveau, question.id);
      
      // Si première tentative, gagner de l'argent
      if (premiereTentative) {
        int gain = getGainPourQuestion(question);
        _wallet.ajouter(gain, raison: 'Bonne réponse niveau $niveau');
        _user.solde = _wallet.balance; // Mettre à jour le solde dans user
        ajouterPoints(question.points);
      }
      
      // Retirer des questions ratées si c'était raté avant
      if (_user.questionsRatees[niveau]?.contains(question.id) ?? false) {
        _user.questionsRatees[niveau]!.remove(question.id);
      }
      
    } else {
      // Marquer comme ratée
      _user.ajouterQuestionRatee(niveau, question.id);
      
      // Pénalité pour les abonnés
      if (_user.estAbonne) {
        bool penaliteAppliquee = _wallet.penalite(1);
        if (penaliteAppliquee) {
          _user.solde = _wallet.balance;
        }
      }
      
      retirerPoints(5);
    }
    
    _saveUserData();
    notifyListeners();
  }
  
  // Obtenir les questions pour un niveau (priorité aux ratées)
  List<Question> getQuestionsPourNiveau(int niveau) {
    final toutesQuestions = _questionsDisponibles
        .where((q) => q.niveau == niveau)
        .toList();
    
    // Questions ratées à réviser
    final aRevoir = _user.getQuestionsARevoir(niveau);
    
    if (aRevoir.isNotEmpty) {
      // Priorité aux questions ratées
      final questionsARevoir = toutesQuestions
          .where((q) => aRevoir.contains(q.id))
          .toList()
          ..shuffle();
      return questionsARevoir;
    }
    
    // Sinon, nouvelles questions non encore vues
    final dejaVues = [
      ...?(_user.questionsReussies[niveau]),
      ...?(_user.questionsRatees[niveau]),
    ];
    
    final nouvelles = toutesQuestions
        .where((q) => !dejaVues.contains(q.id))
        .toList()
        ..shuffle();
    
    return nouvelles.isNotEmpty ? nouvelles : toutesQuestions..shuffle();
  }
  
  // Obtenir les questions pour un niveau spécifique
  List<Question> getQuestionsForNiveau(int niveau) {
    return getQuestionsPourNiveau(niveau);
  }
  
  // Ajouter des points
  void ajouterPoints(int points) {
    _user.points += points;
    _verifierNiveau();
    _saveUserData();
    notifyListeners();
  }
  
  // Retirer des points (pénalité)
  void retirerPoints(int points) {
    _user.points = (_user.points - points).clamp(0, double.infinity).toInt();
    _saveUserData();
    notifyListeners();
  }
  
  // Vérifier si l'utilisateur monte de niveau
  void _verifierNiveau() {
    int nouveauNiveau = Helpers.calculerNiveau(_user.points);
    if (nouveauNiveau > _user.niveau) {
      _user.niveau = nouveauNiveau;
      _niveauxCompletes[nouveauNiveau] = false;
    }
  }
  
  // Marquer une question comme répondue
  void marquerQuestionRepondue(int niveau, int questionId) {
    if (!_reponsesUtilisateur.containsKey(niveau)) {
      _reponsesUtilisateur[niveau] = [];
    }
    if (!_reponsesUtilisateur[niveau]!.contains(questionId)) {
      _reponsesUtilisateur[niveau]!.add(questionId);
    }
    _saveUserData();
  }
  
  // Vérifier si un niveau est complété
  bool isNiveauComplet(int niveau) {
    final questionsNiveau = _questionsDisponibles
        .where((q) => q.niveau == niveau)
        .length;
    final reponsesNiveau = _reponsesUtilisateur[niveau]?.length ?? 0;
    return reponsesNiveau >= questionsNiveau;
  }
  
  // Marquer un niveau comme complété
  void completerNiveau(int niveau, bool aReussi) {
    _niveauxCompletes[niveau] = aReussi;
    if (aReussi && niveau == _user.niveau) {
      _user.niveau = niveau + 1;
    }
    _saveUserData();
    notifyListeners();
  }
  
  // ⚠️ CORRIGÉ : Ajout d'une méthode pour sauvegarder un score
  void sauvegarderScore(Score score) {
    _historiqueScores.add(score);
    
    // Trier et limiter les scores
    _historiqueScores.sort((a, b) => b.points.compareTo(a.points));
    if (_historiqueScores.length > 50) {
      _historiqueScores = _historiqueScores.take(50).toList();
    }
    
    _saveUserData();
    notifyListeners();
  }
  
  // ⚠️ CORRIGÉ : Terminer une partie avec plus de détails
  void terminerPartie({
    required bool aGagne,
    required int pointsGagnes,
    required int bonnesReponses,
    required int totalQuestions,
    required double tempsMoyen,
    required int niveauJoue,  // 🔥 NOUVEAU : paramètre pour le niveau joué
  }) {
    _user.partiesJouees++;
    if (aGagne) {
      _user.partiesGagnees++;
    }
    
    // Ajouter à l'historique simplifié
    _historiqueParties.insert(0, {
      'date': DateTime.now().toIso8601String(),
      'aGagne': aGagne,
      'points': _user.points,
      'niveau': _user.niveau,  // niveau global du joueur
    });
    
    // Créer et sauvegarder le score détaillé
    final score = Score(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      points: pointsGagnes,
      niveau: niveauJoue,  // ✅ CORRIGÉ : utilise le paramètre passé
      bonnesReponses: bonnesReponses,
      totalQuestions: totalQuestions,
      tempsMoyen: tempsMoyen,
      aGagne: aGagne,
    );
    
    // Utiliser la nouvelle méthode pour sauvegarder
    sauvegarderScore(score);
    
    // Limiter l'historique simplifié
    if (_historiqueParties.length > 50) {
      _historiqueParties = _historiqueParties.sublist(0, 50);
    }
    
    _saveUserData();
    notifyListeners();
  }
  
  // Inscription (après niveau 1)
  Future<void> inscrire(String nom, String telephone) async {
    _user.nom = nom;
    _user.estInscrit = true;
    // Sauvegarder téléphone pour les retraits (dans les préférences)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userTelephone', telephone);
    await _saveUserData();
    notifyListeners();
  }
  
  // Abonnement (après niveau 2)
  Future<void> abonner() async {
    if (_user.niveau >= 2) {
      _user.estAbonne = true;
      _user.dateAbonnement = DateTime.now();
      await _saveUserData();
      notifyListeners();
    }
  }
  
  // Retirer de l'argent
  Future<bool> retirerArgent(int montant, String operateur, String telephone) async {
    if (montant < 300) {
      throw Exception('Montant minimum de retrait: 300 FCFA');
    }
    
    final success = _wallet.retirer(montant, operateur, telephone);
    if (success) {
      _user.solde = _wallet.balance;
      await _saveUserData();
      notifyListeners();
    }
    return success;
  }
  
  // Se désabonner
  void desabonner() {
    _user.estAbonne = false;
    _user.dateAbonnement = null;
    _saveUserData();
    notifyListeners();
  }
  
  // Changer le nom de l'utilisateur
  void changerNom(String nouveauNom) {
    if (nouveauNom.trim().isNotEmpty) {
      _user.nom = nouveauNom.trim();
      _saveUserData();
      notifyListeners();
    }
  }
  
  // Réinitialiser la progression
  Future<void> resetProgression() async {
    _user.points = 0;
    _user.niveau = 1;
    _user.partiesJouees = 0;
    _user.partiesGagnees = 0;
    _user.solde = 0;
    _user.questionsRatees.clear();
    _user.questionsReussies.clear();
    _reponsesUtilisateur.clear();
    _niveauxCompletes.clear();
    _historiqueParties.clear();
    _historiqueScores.clear();
    _wallet = Wallet();
    
    await _saveUserData();
    notifyListeners();
  }
  
  // Obtenir les questions pour un niveau avec ordre aléatoire
  List<Question> getRandomizedQuestions(int niveau) {
    return Helpers.getRandomizedQuestions(_questionsDisponibles, niveau);
  }
  
  // Obtenir le pourcentage de complétion d'un niveau
  double getNiveauCompletion(int niveau) {
    final questionsNiveau = _questionsDisponibles
        .where((q) => q.niveau == niveau)
        .length;
    if (questionsNiveau == 0) return 0.0;
    final reponsesNiveau = _reponsesUtilisateur[niveau]?.length ?? 0;
    return reponsesNiveau / questionsNiveau;
  }
  
  // Obtenir le nombre de questions répondues pour un niveau
  int getNiveauReponses(int niveau) {
    return _reponsesUtilisateur[niveau]?.length ?? 0;
  }
  
  // Obtenir le nombre total de questions pour un niveau
  int getNiveauTotalQuestions(int niveau) {
    return _questionsDisponibles.where((q) => q.niveau == niveau).length;
  }
  
  // Vérifier si l'utilisateur peut jouer à un niveau
  bool canPlayNiveau(int niveau) {
    return _user.peutJouerNiveau(niveau);
  }
  
  // Obtenir les statistiques de l'utilisateur
  Map<String, dynamic> getStatistics() {
    final totalQuestions = _questionsDisponibles.length;
    final questionsRepondues = _reponsesUtilisateur.values
        .expand((list) => list)
        .length;
    
    final tauxReussite = _user.partiesJouees > 0
        ? (_user.partiesGagnees / _user.partiesJouees * 100).toStringAsFixed(1)
        : '0';
    
    return {
      'totalQuestions': totalQuestions,
      'questionsRepondues': questionsRepondues,
      'progressionGlobale': (questionsRepondues / totalQuestions * 100).toStringAsFixed(1),
      'tauxReussite': tauxReussite,
      'partiesJouees': _user.partiesJouees,
      'partiesGagnees': _user.partiesGagnees,
      'pointsTotal': _user.points,
      'meilleurScore': meilleurScore?.points ?? 0,
      'scoreMoyen': scoreMoyen.toStringAsFixed(0),
      'meilleurNiveau': meilleurNiveauAtteint,
      'victoiresConsecutives': victoiresConsecutives,
      'solde': _wallet.balance,
    };
  }
  
  // Obtenir le classement personnel
  List<Map<String, dynamic>> getLeaderboard() {
    return meilleursScores.take(10).map((score) {
      return {
        'nom': 'Partie ${_formatDate(score.date)}',
        'points': score.points,
        'avatar': score.aGagne ? '🏆' : '🎯',
        'niveau': score.niveau,
        'date': score.date,
        'taux': score.tauxReussite.toStringAsFixed(0),
      };
    }).toList();
  }
  
  // Helper pour formater la date
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
  
  // Obtenir les récompenses débloquées
  List<Map<String, dynamic>> getUnlockedRewards() {
    final rewards = <Map<String, dynamic>>[];
    
    if (_user.points >= 100) {
      rewards.add({
        'titre': 'Débutant',
        'description': 'Atteindre 100 points',
        'icone': Icons.star,
        'couleur': Colors.green,
      });
    }
    if (_user.points >= 500) {
      rewards.add({
        'titre': 'Amateur',
        'description': 'Atteindre 500 points',
        'icone': Icons.stars,
        'couleur': Colors.blue,
      });
    }
    if (_user.points >= 1000) {
      rewards.add({
        'titre': 'Initié',
        'description': 'Atteindre 1000 points',
        'icone': Icons.emoji_events,
        'couleur': Colors.purple,
      });
    }
    if (_user.partiesJouees >= 10) {
      rewards.add({
        'titre': 'Joueur régulier',
        'description': 'Jouer 10 parties',
        'icone': Icons.sports_score,
        'couleur': Colors.orange,
      });
    }
    if (_user.estAbonne) {
      rewards.add({
        'titre': 'Membre Premium',
        'description': 'S\'abonner à l\'application',
        'icone': Icons.workspace_premium,
        'couleur': Colors.amber,
      });
    }
    if (meilleurScore != null && meilleurScore!.points >= 2000) {
      rewards.add({
        'titre': 'Champion',
        'description': 'Dépasser 2000 points en une partie',
        'icone': Icons.military_tech,
        'couleur': Colors.red,
      });
    }
    if (victoiresConsecutives >= 5) {
      rewards.add({
        'titre': 'En feu',
        'description': '5 victoires consécutives',
        'icone': Icons.whatshot,
        'couleur': Colors.deepOrange,
      });
    }
    if (_wallet.balance >= 1000) {
      rewards.add({
        'titre': 'Économe',
        'description': 'Atteindre 1000 FCFA en cagnotte',
        'icone': Icons.savings,
        'couleur': Colors.green,
      });
    }
    
    return rewards;
  }
  
  // Obtenir le prochain objectif
  Map<String, dynamic> getNextObjective() {
    final pointsPourProchainNiveau = _user.niveau * AppConstants.pointsPourNiveauSuivant;
    final pointsRestants = pointsPourProchainNiveau - _user.points;
    
    // Vérifier s'il y a un record à battre
    if (meilleurScore != null) {
      final pointsPourRecord = meilleurScore!.points + 100 - _user.points;
      if (pointsPourRecord > 0 && pointsPourRecord < pointsRestants) {
        return {
          'type': 'record',
          'titre': 'Battre ton record',
          'progression': _user.points / (meilleurScore!.points + 100),
          'pointsRestants': pointsPourRecord,
          'description': 'Gagne $pointsPourRecord points pour battre ton record (${meilleurScore!.points} pts)',
        };
      }
    }
    
    return {
      'type': 'niveau',
      'titre': 'Niveau ${_user.niveau + 1}',
      'progression': _user.points / pointsPourProchainNiveau,
      'pointsRestants': pointsRestants,
      'description': 'Gagnez $pointsRestants points pour atteindre le niveau ${_user.niveau + 1}',
    };
  }
  
  // Sauvegarder la progression après une question
  void saveQuestionResult(int niveau, int questionId, bool correct) {
    marquerQuestionRepondue(niveau, questionId);
    
    if (correct) {
      ajouterPoints(AppConstants.pointsParBonneReponse);
    } else {
      retirerPoints(AppConstants.penaliteMauvaiseReponse);
    }
    
    if (isNiveauComplet(niveau)) {
      completerNiveau(niveau, true);
    }
    
    notifyListeners();
  }
  
  // Vérifier si l'utilisateur a déjà répondu à une question
  bool hasAnsweredQuestion(int niveau, int questionId) {
    return _reponsesUtilisateur[niveau]?.contains(questionId) ?? false;
  }
  
  // Obtenir le rang de l'utilisateur
  String getUserRank() {
    return Helpers.getRank(_user.points);
  }
  
  // Obtenir la couleur du rang
  Color getUserRankColor() {
    if (_user.points < 100) return Colors.grey;
    if (_user.points < 500) return Colors.green;
    if (_user.points < 1000) return Colors.blue;
    if (_user.points < 2000) return Colors.purple;
    if (_user.points < 3500) return Colors.orange;
    if (_user.points < 5000) return Colors.red;
    return Colors.amber;
  }
  
  // Obtenir le prochain niveau débloquable
  int? getNextUnlockableNiveau() {
    for (int i = 1; i <= 20; i++) {
      if (!_niveauxCompletes.containsKey(i) && canPlayNiveau(i)) {
        return i;
      }
    }
    return null;
  }
  
  // Vérifier si une nouvelle fonctionnalité est débloquée
  bool isFeatureUnlocked(String feature) {
    switch (feature) {
      case 'classement':
        return _user.points >= 50;
      case 'statistiques':
        return _user.partiesJouees >= 5;
      case 'defis':
        return _user.niveau >= 3;
      case 'recompenses':
        return _user.points >= 200;
      case 'retrait':
        return _wallet.balance >= 300;
      default:
        return false;
    }
  }
  
  // Nettoyer toutes les données
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _createDefaultUser();
    _reponsesUtilisateur.clear();
    _niveauxCompletes.clear();
    _historiqueParties.clear();
    _historiqueScores.clear();
    _wallet = Wallet();
    notifyListeners();
  }
}