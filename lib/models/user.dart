class User {
  final String id;
  String nom;
  int points;
  int niveau;
  int partiesJouees;
  int partiesGagnees;
  DateTime derniereConnexion;
  bool estAbonne;
  DateTime? dateAbonnement;
  
  // Système d'argent
  int solde;
  bool estInscrit;
  Map<int, List<int>> questionsRatees;
  Map<int, List<int>> questionsReussies;

  User({
    required this.id,
    required this.nom,
    this.points = 0,
    this.niveau = 1,
    this.partiesJouees = 0,
    this.partiesGagnees = 0,
    required this.derniereConnexion,
    this.estAbonne = false,
    this.dateAbonnement,
    this.solde = 0,
    this.estInscrit = false,
    Map<int, List<int>>? questionsRatees,
    Map<int, List<int>>? questionsReussies,
  })  : questionsRatees = questionsRatees ?? {},
        questionsReussies = questionsReussies ?? {};

  double get ratioVictoire {
    if (partiesJouees == 0) return 0;
    return partiesGagnees / partiesJouees;
  }

  int get pointsProchainNiveau => niveau * 100;
  
  // Vérifier si l'utilisateur peut s'abonner
  bool get peutSAbonner => niveau >= 2;
  
  // Vérifier si l'utilisateur peut jouer un niveau
  bool peutJouerNiveau(int niveauCible) {
    if (niveauCible <= 1) return true;
    if (niveauCible == 2) return estInscrit;
    if (niveauCible > 2) return estAbonne;
    return false;
  }
  
  // Ajouter une question ratée
  void ajouterQuestionRatee(int niveau, int questionId) {
    if (!questionsRatees.containsKey(niveau)) {
      questionsRatees[niveau] = [];
    }
    if (!questionsRatees[niveau]!.contains(questionId)) {
      questionsRatees[niveau]!.add(questionId);
    }
  }
  
  // Ajouter une question réussie
  void ajouterQuestionReussie(int niveau, int questionId) {
    if (!questionsReussies.containsKey(niveau)) {
      questionsReussies[niveau] = [];
    }
    if (!questionsReussies[niveau]!.contains(questionId)) {
      questionsReussies[niveau]!.add(questionId);
    }
  }
  
  // Obtenir les questions à réviser (ratées)
  List<int> getQuestionsARevoir(int niveau) {
    return questionsRatees[niveau] ?? [];
  }
}