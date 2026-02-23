import 'dart:math';
import 'package:flutter/material.dart';
import 'package:benin_quiz/models/question.dart';
import 'package:benin_quiz/utils/constants.dart';

class Helpers {
  // Mélanger une liste
  static List<T> shuffleList<T>(List<T> list) {
    final random = Random();
    final shuffled = List<T>.from(list);
    for (var i = shuffled.length - 1; i > 0; i--) {
      final j = random.nextInt(i + 1);
      final temp = shuffled[i];
      shuffled[i] = shuffled[j];
      shuffled[j] = temp;
    }
    return shuffled;
  }

  // Obtenir un message aléatoire
  static String getRandomMessage(bool isSuccess) {
    final random = Random();
    final messages = isSuccess ? AppConstants.messagesSucces : AppConstants.messagesEchec;
    return messages[random.nextInt(messages.length)];
  }

  // Formater les points
  static String formatPoints(int points) {
    if (points >= 1000000) {
      return '${(points / 1000000).toStringAsFixed(1)}M';
    } else if (points >= 1000) {
      return '${(points / 1000).toStringAsFixed(1)}K';
    }
    return points.toString();
  }

  // Calculer le niveau en fonction des points
  static int calculerNiveau(int points) {
    return (points / AppConstants.pointsPourNiveauSuivant).floor() + 1;
  }

  // Obtenir la couleur du niveau
  static Color getNiveauColor(int niveau) {
    final colors = [
      Colors.green,
      Colors.blue,
      Colors.purple,
      Colors.orange,
      Colors.red,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.amber,
      Colors.brown,
    ];
    return colors[(niveau - 1) % colors.length];
  }

  // Vérifier si c'est une question Vrai/Faux (10% de chance)
  static bool isTrueFalseQuestion() {
    final random = Random();
    return random.nextInt(10) == 0; // 10% de chance
  }

  // Obtenir les questions pour un niveau avec un ordre aléatoire
  static List<Question> getRandomizedQuestions(List<Question> questions, int niveau) {
    final niveauQuestions = questions.where((q) => q.niveau == niveau).toList();
    return shuffleList(niveauQuestions);
  }

  // Formater la date
  static String formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      return 'Il y a ${(difference.inDays / 365).floor()} an(s)';
    } else if (difference.inDays > 30) {
      return 'Il y a ${(difference.inDays / 30).floor()} mois';
    } else if (difference.inDays > 0) {
      return 'Il y a ${difference.inDays} jour(s)';
    } else if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours} heure(s)';
    } else if (difference.inMinutes > 0) {
      return 'Il y a ${difference.inMinutes} minute(s)';
    } else {
      return 'À l\'instant';
    }
  }

  // Obtenir l'icône pour une catégorie
  static IconData getCategoryIcon(String categorie) {
    switch (categorie.toLowerCase()) {
      case 'histoire':
        return Icons.history_edu;
      case 'géographie':
        return Icons.map;
      case 'culture':
        return Icons.palette;
      case 'traditions':
        return Icons.emoji_people;
      case 'politique':
        return Icons.account_balance;
      case 'football':
        return Icons.sports_soccer;
      case 'personnalités':
        return Icons.person;
      case 'gastronomie':
        return Icons.restaurant;
      case 'musique':
        return Icons.music_note;
      case 'art':
        return Icons.brush;
      default:
        return Icons.help;
    }
  }

  // Générer une couleur aléatoire
  static Color getRandomColor() {
    final random = Random();
    return Color.fromARGB(
      255,
      random.nextInt(256),
      random.nextInt(256),
      random.nextInt(256),
    );
  }

  // Calculer le pourcentage de progression
  static double calculerProgression(int pointsActuels, int pointsObjectif) {
    if (pointsObjectif == 0) return 0.0;
    return (pointsActuels / pointsObjectif).clamp(0.0, 1.0);
  }

  // Obtenir un texte de difficulté
  static String getDifficulteText(int niveau) {
    if (niveau <= 3) return 'Facile';
    if (niveau <= 6) return 'Moyen';
    if (niveau <= 9) return 'Difficile';
    if (niveau <= 12) return 'Expert';
    return 'Légendaire';
  }

  // Formater le temps de jeu
  static String formatGameTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  // Tronquer le texte
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  // Vérifier si l'utilisateur peut passer au niveau suivant
  static bool canProgressToNextLevel(int pointsActuels, int niveauActuel) {
    final pointsRequis = niveauActuel * AppConstants.pointsPourNiveauSuivant;
    return pointsActuels >= pointsRequis;
  }

  // Obtenir le rang basé sur les points
  static String getRank(int points) {
    if (points < 100) return 'Débutant';
    if (points < 500) return 'Amateur';
    if (points < 1000) return 'Initié';
    if (points < 2000) return 'Connaisseur';
    if (points < 3500) return 'Expert';
    if (points < 5000) return 'Maître';
    return 'Légende';
  }
}