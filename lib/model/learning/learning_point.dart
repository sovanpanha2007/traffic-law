import 'package:traffic_law/model/learning/lesson_card.dart';
import 'package:traffic_law/model/quiz/quiz.dart';

abstract class LearningPoint {
  final String id;
  final String title;

  const LearningPoint({required this.id, required this.title});
}

class LessonPoint extends LearningPoint {
  final List<LessonCard> cards;

  const LessonPoint({
    required super.id,
    required super.title,
    required this.cards,
  });
}

class QuizPoint extends LearningPoint {
  final Quiz quiz;

  const QuizPoint({
    required super.id,
    required super.title,
    required this.quiz,
  });
}
