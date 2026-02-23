class Question {
  final int id;
  final String text;
  final List<String> options;
  final int correctOptionIndex;
  final String? imagePath;
  final String categorie;
  final int niveau;
  final bool isTrueFalse;
  final String explication;
  final int points;

  Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctOptionIndex,
    this.imagePath,
    required this.categorie,
    required this.niveau,
    required this.isTrueFalse,
    required this.explication,
    required this.points,
  });

  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      id: map['id'],
      text: map['text'],
      options: List<String>.from(map['options']),
      correctOptionIndex: map['correctOptionIndex'],
      imagePath: map['imagePath'],
      categorie: map['categorie'],
      niveau: map['niveau'],
      isTrueFalse: map['isTrueFalse'] ?? false,
      explication: map['explication'],
      points: map['points'],
    );
  }
}