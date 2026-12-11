import 'package:traffic_law/model/quiz/question.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';

enum QuizType { topic, finalExam }

class Quiz {
  static const passPercent = 80;
  static const topicTimeLimit = Duration(minutes: 10);
  static const finalExamTimeLimit = Duration(hours: 1);

  final String id;
  final QuizType type;
  final List<Question> questions;
  final List<QuizAttempt> attempts;

  const Quiz({
    required this.id,
    this.type = QuizType.topic,
    required this.questions,
    this.attempts = const [],
  });

  Duration get timeLimit => switch (type) {
    QuizType.topic => topicTimeLimit,
    QuizType.finalExam => finalExamTimeLimit,
  };

  // passed = submitted and at least passPercent correct
  bool isPassedBy(QuizAttempt attempt) {
    final total = questions.length;
    if (total == 0 || !attempt.isSubmitted) return false;
    return attempt.correctCount * 100 >= passPercent * total;
  }
}
