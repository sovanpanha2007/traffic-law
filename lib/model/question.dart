import 'package:traffic_law/model/localized_text.dart';

class AnswerOption {
  final String id;
  final LocalizedText text;
  final String? imagePath;

  const AnswerOption({required this.id, required this.text, this.imagePath});
}

class Question {
  final String id;
  final LocalizedText text;
  final String? imagePath;
  final List<AnswerOption> options;
  final String correctOptionId;
  final LocalizedText explanation;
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
