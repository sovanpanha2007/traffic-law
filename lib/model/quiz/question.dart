class AnswerOption {
  final String id;
  final String text;
  final String? imagePath;

  const AnswerOption({required this.id, required this.text, this.imagePath});

  factory AnswerOption.fromJson(Map<String, dynamic> json) {
    return AnswerOption(
      id: json['id'] as String,
      text: json['text'] as String,
      imagePath: json['imagePath'] as String?,
    );
  }
}

class Question {
  final String id;
  final String text;
  final String? imagePath;
  final List<AnswerOption> options;
  final String correctOptionId;
  final String explanation;
  final String? lessonPointId;

  const Question({
    required this.id,
    required this.text,
    this.imagePath,
    required this.options,
    required this.correctOptionId,
    required this.explanation,
    this.lessonPointId,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final optionsJson = json['options'] as List<dynamic>;
    return Question(
      id: json['id'] as String,
      text: json['text'] as String,
      imagePath: json['imagePath'] as String?,
      options: optionsJson
          .map((o) => AnswerOption.fromJson(o as Map<String, dynamic>))
          .toList(),
      correctOptionId: json['correctOptionId'] as String,
      explanation: json['explanation'] as String,
      lessonPointId: json['lessonPointId'] as String?,
    );
  }
}
