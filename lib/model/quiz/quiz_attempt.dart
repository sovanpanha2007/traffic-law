import 'package:traffic_law/model/quiz/user_answer.dart';

class QuizAttempt {
  final String id;
  final String quizId;
  final DateTime startedAt;
  final DateTime? submittedAt;
  final List<UserAnswer> answers;

  const QuizAttempt({
    required this.id,
    required this.quizId,
    required this.startedAt,
    this.submittedAt,
    this.answers = const [],
  });

  bool get isSubmitted => submittedAt != null;

  int get correctCount => answers.where((a) => a.isCorrect).length;

  int get wrongCount => answers.where((a) => !a.isCorrect).length;
}
