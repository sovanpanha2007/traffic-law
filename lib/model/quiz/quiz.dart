import 'package:traffic_law/model/quiz/question.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';

enum QuizType { topic, finalExam }

class Quiz {
  static const passPercent = 80;
  static const weakPercent = 70; // a topic below this is weak
  static const topicTimeLimit = Duration(minutes: 10);
  static const finalExamTimeLimit = Duration(hours: 1);
  static const finalExamSize = 50; // questions in the final exam

  final String id;
  final QuizType type;
  final String? imagePath; // the badge picture
  final List<Question> questions;
  final List<QuizAttempt> attempts;

  const Quiz({
    required this.id,
    this.type = QuizType.topic,
    this.imagePath,
    required this.questions,
    this.attempts = const [],
  });

  // attempts are not stored in json, they start empty
  factory Quiz.fromJson(Map<String, dynamic> json) {
    final questionsJson = json['questions'] as List<dynamic>;
    final typeName = json['type'] as String?;
    return Quiz(
      id: json['id'] as String,
      type: typeName == null
          ? QuizType.topic
          : QuizType.values.byName(typeName),
      imagePath: json['imagePath'] as String?,
      questions: questionsJson
          .map((q) => Question.fromJson(q as Map<String, dynamic>))
          .toList(),
    );
  }

  Duration get timeLimit => switch (type) {
    QuizType.topic => topicTimeLimit,
    QuizType.finalExam => finalExamTimeLimit,
  };

  // correct answers needed to pass, rounded up
  int get passCount => (questions.length * passPercent / 100).ceil();

  // passed = submitted and at least passPercent correct
  bool isPassedBy(QuizAttempt attempt) {
    final total = questions.length;
    if (total == 0 || !attempt.isSubmitted) return false;
    return attempt.correctCount * 100 >= passPercent * total;
  }

  // right answers of the latest finished attempt, 0 when there is none
  int get correctCount {
    int count = 0;
    for (final attempt in attempts) {
      if (attempt.isSubmitted) count = attempt.correctCount; // later ones win
    }
    return count;
  }

  // questions of the latest finished attempt, 0 when there is none; a question
  // without an answer counts as wrong
  int get answerCount {
    int count = 0;
    for (final attempt in attempts) {
      if (attempt.isSubmitted) count = questions.length;
    }
    return count;
  }
}
