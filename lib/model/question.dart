// question.dart
abstract class Question {
  final int id;
  final String text;
  final List<String> options;
  final int correctOptionIndex;

  const Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctOptionIndex,
  });
}

class SignQuestion extends Question {
  final String imgPath; // required for sign topics

  const SignQuestion({
    required super.id,
    required super.text,
    required super.options,
    required super.correctOptionIndex,
    required this.imgPath,
  });
}

class LawQuestion extends Question {
  const LawQuestion({
    required super.id,
    required super.text,
    required super.options,
    required super.correctOptionIndex,
  });
}