class Score {
  final String id;
  final DateTime date;
  final int points;
  final int niveau;
  final int bonnesReponses;
  final int totalQuestions;
  final double tempsMoyen;
  final bool aGagne;

  Score({
    required this.id,
    required this.date,
    required this.points,
    required this.niveau,
    required this.bonnesReponses,
    required this.totalQuestions,
    required this.tempsMoyen,
    required this.aGagne,
  });

  double get tauxReussite => (bonnesReponses / totalQuestions) * 100;

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'points': points,
    'niveau': niveau,
    'bonnesReponses': bonnesReponses,
    'totalQuestions': totalQuestions,
    'tempsMoyen': tempsMoyen,
    'aGagne': aGagne,
  };

  factory Score.fromJson(Map<String, dynamic> json) => Score(
    id: json['id'],
    date: DateTime.parse(json['date']),
    points: json['points'],
    niveau: json['niveau'],
    bonnesReponses: json['bonnesReponses'],
    totalQuestions: json['totalQuestions'],
    tempsMoyen: json['tempsMoyen']?.toDouble() ?? 0.0,
    aGagne: json['aGagne'],
  );
}