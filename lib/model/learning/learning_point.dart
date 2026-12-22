import 'package:traffic_law/model/learning/known_card.dart';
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

  bool isCardKnown(String cardId, List<KnownCard> known) =>
      known.any((k) => k.pointId == id && k.cardId == cardId);

  // Finished = every card known; a lesson with no cards is finished at once.
  bool isFinishedBy(List<KnownCard> known) =>
      cards.every((card) => isCardKnown(card.id, known));
}

class QuizPoint extends LearningPoint {
  final Quiz quiz;

  const QuizPoint({
    required super.id,
    required super.title,
    required this.quiz,
  });
}
