import 'package:traffic_law/model/quiz.dart';
import 'package:traffic_law/model/lesson.dart';

abstract class Topic {
  final int id;
  final String title;

  const Topic({required this.id, required this.title});
}

class SignTopic extends Topic {
  final List<SignLesson> lessons;
  final SignQuiz quiz;

  const SignTopic({
    required super.id,
    required super.title,
    required this.lessons,
    required this.quiz,
  });
}

class LawTopic extends Topic {
  final List<LawLesson> lessons;
  final LawQuiz quiz;

  const LawTopic({
    required super.id,
    required super.title,
    required this.lessons,
    required this.quiz,
  });
}
