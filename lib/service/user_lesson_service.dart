import 'package:traffic_law/model/learning/known_card.dart';
import 'package:traffic_law/model/learning/learning_point.dart';

// Swipe-card lesson: the stack of cards in a round and which cards are known.
class UserLessonService {
  // check setup of lesson
  void validateLesson(LessonPoint point) {
    final seen = <String>{};
    for (final card in point.cards) {
      if (!seen.add(card.id)) {
        throw ArgumentError('Duplicate card id ${card.id}');
      }
    }
  }

  // card ids still to learn, in law order
  List<String> startLessonRound(LessonPoint point, List<KnownCard> known) {
    validateLesson(point);
    return List.unmodifiable([
      for (final card in point.cards)
        if (!point.isCardKnown(card.id, known)) card.id,
    ]);
  }

  // swipe right: the front card leaves the stack
  List<String> swipeKnow(List<String> stack) {
    _requireCard(stack);
    return List.unmodifiable(stack.skip(1));
  }

  // swipe left: the front card goes to the back of the stack
  List<String> swipeDontKnow(List<String> stack) {
    _requireCard(stack);
    return List.unmodifiable([...stack.skip(1), stack.first]);
  }

  // record one card as known, never twice (the lesson is validated in startLessonRound)
  List<KnownCard> markCardKnown({
    required List<KnownCard> known,
    required LessonPoint point,
    required String cardId,
    required DateTime knownAt,
  }) {
    if (!point.cards.any((c) => c.id == cardId)) {
      throw ArgumentError('Card $cardId does not belong to lesson ${point.id}');
    }
    if (point.isCardKnown(cardId, known)) return known;
    return List.unmodifiable([
      ...known,
      KnownCard(pointId: point.id, cardId: cardId, knownAt: knownAt),
    ]);
  }

  // "known N of M": N here, M is point.cards.length
  int knownCardCount(LessonPoint point, List<KnownCard> known) =>
      point.cards.where((c) => point.isCardKnown(c.id, known)).length;

  // helper : a swipe needs a card on the stack
  void _requireCard(List<String> stack) {
    if (stack.isEmpty) throw StateError('No card left to swipe');
  }
}
