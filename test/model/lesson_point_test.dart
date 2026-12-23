import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/lesson_card.dart';

import '../support/fixtures.dart';

void main() {
  const card = LessonCard(id: 'c1', title: 'T', body: 'B', article: 'A');

  group('validate', () {
    test('accepts unique card ids', () {
      expect(() => lesson('p1').validate(), returnsNormally);
    });

    test('accepts a lesson with no cards', () {
      expect(() => lesson('p1', cardCount: 0).validate(), returnsNormally);
    });

    test('throws on a duplicate card id', () {
      const point = LessonPoint(id: 'p1', title: 'L', cards: [card, card]);

      expect(point.validate, throwsArgumentError);
    });
  });

  group('hasCard', () {
    test('is true only for a card of this lesson', () {
      final point = lesson('p1');

      expect(point.hasCard('p1-c1'), isTrue);
      expect(point.hasCard('p2-c1'), isFalse);
    });
  });

  group('isCardKnown', () {
    test('needs the same point and card id', () {
      final point = lesson('p1');

      expect(point.isCardKnown('p1-c1', [knownCard('p1', 'p1-c1')]), isTrue);
      expect(point.isCardKnown('p1-c1', [knownCard('p2', 'p1-c1')]), isFalse);
      expect(point.isCardKnown('p1-c1', [knownCard('p1', 'p1-c2')]), isFalse);
    });
  });

  group('isFinishedBy', () {
    test('is true when every card is known', () {
      final point = lesson('p1');

      expect(point.isFinishedBy(allKnown(point)), isTrue);
    });

    test('is false when one card is not known', () {
      final point = lesson('p1');

      expect(point.isFinishedBy(allKnown(point).sublist(1)), isFalse);
    });

    test('is false when the cards are known in another lesson', () {
      final point = lesson('p1');
      final known = [
        for (final card in point.cards) knownCard('other', card.id),
      ];

      expect(point.isFinishedBy(known), isFalse);
    });

    test('is true for a lesson with no cards', () {
      expect(lesson('p1', cardCount: 0).isFinishedBy(const []), isTrue);
    });
  });

  group('knownCardCount', () {
    test('counts known cards of this lesson only', () {
      final count = lesson('p1').knownCardCount([
        knownCard('p1', 'p1-c1'),
        knownCard('p1', 'p1-c3'),
        knownCard('other', 'p1-c2'),
      ]);

      expect(count, 2);
    });

    test('ignores known ids of cards no longer in the lesson', () {
      expect(lesson('p1').knownCardCount([knownCard('p1', 'removed')]), 0);
    });

    test('is 0 for a lesson with no cards', () {
      expect(lesson('p1', cardCount: 0).knownCardCount(const []), 0);
    });
  });
}
