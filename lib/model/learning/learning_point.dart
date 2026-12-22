import 'package:traffic_law/model/common/unique_ids.dart';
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

  // check setup: card ids are unique
  void validate() => requireUniqueIds(cards.map((c) => c.id), 'card id');

  bool hasCard(String cardId) => cards.any((c) => c.id == cardId);

  bool isCardKnown(String cardId, List<KnownCard> known) =>
      known.any((k) => k.pointId == id && k.cardId == cardId);

  // finished = every card known; a lesson with no cards is finished at once
  bool isFinishedBy(List<KnownCard> known) =>
      cards.every((card) => isCardKnown(card.id, known));

  // "known N of M": N here, M is cards.length
  int knownCardCount(List<KnownCard> known) =>
      cards.where((c) => isCardKnown(c.id, known)).length;
}

class QuizPoint extends LearningPoint {
  final Quiz quiz;

  const QuizPoint({
    required super.id,
    required super.title,
    required this.quiz,
  });
}
