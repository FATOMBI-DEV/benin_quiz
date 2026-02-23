class Wallet {
  int balance;
  final List<Transaction> transactions;
  
  Wallet({
    this.balance = 0,
    List<Transaction>? transactions,
  }) : transactions = transactions ?? [];

  // Retirer de l'argent
  bool retirer(int montant, String operateur, String telephone) {
    if (montant < 300) return false;
    if (balance < montant) return false;
    
    balance -= montant;
    transactions.add(Transaction(
      montant: -montant,
      type: 'retrait',
      operateur: operateur,
      telephone: telephone,
      date: DateTime.now(),
    ));
    return true;
  }

  // Ajouter de l'argent (gain)
  void ajouter(int montant, {required String raison}) {
    balance += montant;
    transactions.add(Transaction(
      montant: montant,
      type: 'gain',
      raison: raison,
      date: DateTime.now(),
    ));
  }

  // Pénalité (mauvaise réponse)
  bool penalite(int montant) {
    if (balance < montant) return false;
    balance -= montant;
    transactions.add(Transaction(
      montant: -montant,
      type: 'penalite',
      date: DateTime.now(),
    ));
    return true;
  }
}

class Transaction {
  final int montant;
  final String type; // 'gain', 'penalite', 'retrait'
  final String? operateur;
  final String? telephone;
  final String? raison;
  final DateTime date;

  Transaction({
    required this.montant,
    required this.type,
    this.operateur,
    this.telephone,
    this.raison,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'montant': montant,
    'type': type,
    'operateur': operateur,
    'telephone': telephone,
    'raison': raison,
    'date': date.toIso8601String(),
  };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    montant: json['montant'],
    type: json['type'],
    operateur: json['operateur'],
    telephone: json['telephone'],
    raison: json['raison'],
    date: DateTime.parse(json['date']),
  );
}