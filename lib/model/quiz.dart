import 'package:traffic_law/model/question.dart';
import 'package:traffic_law/model/quiz_result.dart';

abstract class Quiz {
  final int id;
  final int topicId;
  final List<QuizResult> results;

  const Quiz({
    required this.id,
    required this.topicId,
    this.results = const [],
  });
}

class SignQuiz extends Quiz {
  final List<SignQuestion> questions;

  const SignQuiz({
    required super.id,
    required super.topicId,
    required this.questions,
    super.results = const [],
  });
}

class LawQuiz extends Quiz {
  final List<LawQuestion> questions;

  const LawQuiz({
    required super.id,
    required super.topicId,
    required this.questions,
    super.results = const [],
  });
}
