import 'package:traffic_law/model/quiz/user_answer.dart';

class QuizAttempt {
  final String id;
  final DateTime startedAt;
  final DateTime? submittedAt;
  final List<UserAnswer> answers;

  const QuizAttempt({
    required this.id,
    required this.startedAt,
    this.submittedAt,
    this.answers = const [],
  });

  factory QuizAttempt.fromJson(Map<String, dynamic> json) {
    final submittedAt = json['submittedAt'] as String?;
    return QuizAttempt(
      id: json['id'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      submittedAt: submittedAt == null ? null : DateTime.parse(submittedAt),
      answers: (json['answers'] as List<dynamic>)
          .map((a) => UserAnswer.fromJson(a as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'startedAt': startedAt.toIso8601String(),
    'submittedAt': submittedAt?.toIso8601String(),
    'answers': [for (final answer in answers) answer.toJson()],
  };

  bool get isSubmitted => submittedAt != null;

  int get correctCount => answers.where((a) => a.isCorrect).length;

  int get wrongCount => answers.where((a) => !a.isCorrect).length;
}
