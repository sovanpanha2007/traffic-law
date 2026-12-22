import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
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

  group('isCardKnown', () {
    test('needs the same point and card id', () {
      final point = lesson('p1');

      expect(point.isCardKnown('p1-c1', [knownCard('p1', 'p1-c1')]), isTrue);
      expect(point.isCardKnown('p1-c1', [knownCard('p2', 'p1-c1')]), isFalse);
      expect(point.isCardKnown('p1-c1', [knownCard('p1', 'p1-c2')]), isFalse);
    });
  });
}
