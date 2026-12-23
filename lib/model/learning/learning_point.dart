import 'package:traffic_law/model/common/unique_ids.dart';
import 'package:traffic_law/model/learning/known_card.dart';
import 'package:traffic_law/model/learning/lesson_card.dart';
import 'package:traffic_law/model/quiz/quiz.dart';

abstract class LearningPoint {
  final String id;
  final String title;

  const LearningPoint({required this.id, required this.title});

  factory LearningPoint.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    switch (type) {
      case 'lesson':
        return LessonPoint.fromJson(json);
      case 'quiz':
        return QuizPoint.fromJson(json);
      default:
        throw ArgumentError('Unknown point type: $type');
    }
  }
}

class LessonPoint extends LearningPoint {
  final List<LessonCard> cards;

  const LessonPoint({
    required super.id,
    required super.title,
    required this.cards,
  });

  factory LessonPoint.fromJson(Map<String, dynamic> json) {
    return LessonPoint(
      id: json['id'] as String,
      title: json['title'] as String,
      cards: (json['cards'] as List<dynamic>)
          .map((c) => LessonCard.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }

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

  factory QuizPoint.fromJson(Map<String, dynamic> json) {
    return QuizPoint(
      id: json['id'] as String,
      title: json['title'] as String,
      quiz: Quiz.fromJson(json['quiz'] as Map<String, dynamic>),
    );
  }
}
