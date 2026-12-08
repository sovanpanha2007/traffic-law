import 'package:traffic_law/model/question.dart';
import 'package:traffic_law/model/quiz_attempt.dart';

enum QuizType { topic, finalExam }

class Quiz {
  final String id;
  final String? learningPointId;
  final QuizType type;
  final int passPercent;
  final Duration timeLimit;
  final List<Question> questions;
  final List<QuizAttempt> attempts;

  const Quiz({
    required this.id,
    this.learningPointId,
    this.type = QuizType.topic,
    this.passPercent = 80,
    this.timeLimit = const Duration(minutes: 10),
    required this.questions,
    this.attempts = const [],
  });
}
