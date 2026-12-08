class AnswerOption {
  final String id;
  final String text;
  final String? imagePath;

  const AnswerOption({required this.id, required this.text, this.imagePath});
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
}
