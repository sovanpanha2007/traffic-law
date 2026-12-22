import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/lesson_card.dart';
import 'package:traffic_law/service/user_progress_service.dart';

import '../support/fixtures.dart';

void main() {
  final service = UserProgressService();

  group('isLessonFinished', () {
    test('is true when every card is known', () {
      final point = lesson('p1');

      expect(service.isLessonFinished(point, allKnown(point)), isTrue);
    });

    test('is false when one card is not known', () {
      final point = lesson('p1');

      expect(
        service.isLessonFinished(point, allKnown(point).sublist(1)),
        isFalse,
      );
    });

    test('is false when the cards are known in another lesson', () {
      final point = lesson('p1');
      final known = [
        for (final card in point.cards) knownCard('other', card.id),
      ];

      expect(service.isLessonFinished(point, known), isFalse);
    });

    test('is true for a lesson with no cards', () {
      expect(
        service.isLessonFinished(lesson('p1', cardCount: 0), const []),
        isTrue,
      );
    });
  });

  group('isCardKnown', () {
    test('needs the same point and card id', () {
      final point = lesson('p1');

      expect(
        service.isCardKnown(point, 'p1-c1', [knownCard('p1', 'p1-c1')]),
        isTrue,
      );
      expect(
        service.isCardKnown(point, 'p1-c1', [knownCard('p2', 'p1-c1')]),
        isFalse,
      );
      expect(
        service.isCardKnown(point, 'p1-c1', [knownCard('p1', 'p1-c2')]),
        isFalse,
      );
    });
  });

  group('validateLesson', () {
    test('accepts unique card ids', () {
      expect(() => service.validateLesson(lesson('p1')), returnsNormally);
    });

    test('accepts a lesson with no cards', () {
      expect(
        () => service.validateLesson(lesson('p1', cardCount: 0)),
        returnsNormally,
      );
    });

    test('throws on a duplicate card id', () {
      const card = LessonCard(id: 'c1', title: 'T', body: 'B', article: 'A');
      const point = LessonPoint(id: 'p1', title: 'L', cards: [card, card]);

      expect(() => service.validateLesson(point), throwsArgumentError);
    });
  });

  group('startLessonRound', () {
    test('gives every card in law order when none are known', () {
      final stack = service.startLessonRound(lesson('p1'), const []);

      expect(stack, ['p1-c1', 'p1-c2', 'p1-c3']);
    });

    test('leaves out known cards', () {
      final point = lesson('p1');

      final stack = service.startLessonRound(point, [knownCard('p1', 'p1-c2')]);

      expect(stack, ['p1-c1', 'p1-c3']);
    });

    test('ignores cards known in another lesson', () {
      final stack = service.startLessonRound(lesson('p1'), [
        knownCard('other', 'p1-c1'),
      ]);

      expect(stack, hasLength(3));
    });

    test('is empty when every card is known', () {
      final point = lesson('p1');

      expect(service.startLessonRound(point, allKnown(point)), isEmpty);
    });

    test('throws on a duplicate card id', () {
      const card = LessonCard(id: 'c1', title: 'T', body: 'B', article: 'A');
      const point = LessonPoint(id: 'p1', title: 'L', cards: [card, card]);

      expect(
        () => service.startLessonRound(point, const []),
        throwsArgumentError,
      );
    });
  });

  group('swipeKnow', () {
    test('removes the front card', () {
      expect(service.swipeKnow(['a', 'b', 'c']), ['b', 'c']);
    });

    test('the last card leaves an empty stack', () {
      expect(service.swipeKnow(['a']), isEmpty);
    });

    test('throws on an empty stack', () {
      expect(() => service.swipeKnow(const []), throwsStateError);
    });

    test('does not change the input stack', () {
      final stack = ['a', 'b'];

      service.swipeKnow(stack);

      expect(stack, ['a', 'b']);
    });
  });

  group('swipeDontKnow', () {
    test('moves the front card to the back', () {
      expect(service.swipeDontKnow(['a', 'b', 'c']), ['b', 'c', 'a']);
    });

    test('a single card stays on the stack', () {
      expect(service.swipeDontKnow(['a']), ['a']);
    });

    test('throws on an empty stack', () {
      expect(() => service.swipeDontKnow(const []), throwsStateError);
    });

    test('does not change the input stack', () {
      final stack = ['a', 'b'];

      service.swipeDontKnow(stack);

      expect(stack, ['a', 'b']);
    });
  });

  group('markCardKnown', () {
    test('adds a known card with its point and time', () {
      final known = service.markCardKnown(
        known: const [],
        point: lesson('p1'),
        cardId: 'p1-c2',
        knownAt: completedAt,
      );

      expect(known, hasLength(1));
      expect(known.single.pointId, 'p1');
      expect(known.single.cardId, 'p1-c2');
      expect(known.single.knownAt, completedAt);
    });

    test('does not add the same card twice', () {
      final point = lesson('p1');
      final first = service.markCardKnown(
        known: const [],
        point: point,
        cardId: 'p1-c1',
        knownAt: completedAt,
      );

      final second = service.markCardKnown(
        known: first,
        point: point,
        cardId: 'p1-c1',
        knownAt: completedAt,
      );

      expect(second, hasLength(1));
    });

    test('the same card id in another lesson is a new record', () {
      final known = service.markCardKnown(
        known: [knownCard('other', 'p1-c1')],
        point: lesson('p1'),
        cardId: 'p1-c1',
        knownAt: completedAt,
      );

      expect(known, hasLength(2));
    });

    test('throws for a card not in the lesson', () {
      expect(
        () => service.markCardKnown(
          known: const [],
          point: lesson('p1'),
          cardId: 'p2-c1',
          knownAt: completedAt,
        ),
        throwsArgumentError,
      );
    });

    test('does not change the input list', () {
      final known = [knownCard('p1', 'p1-c1')];

      service.markCardKnown(
        known: known,
        point: lesson('p1'),
        cardId: 'p1-c2',
        knownAt: completedAt,
      );

      expect(known, hasLength(1));
    });
  });

  group('knownCardCount', () {
    test('counts known cards of this lesson only', () {
      final count = service.knownCardCount(lesson('p1'), [
        knownCard('p1', 'p1-c1'),
        knownCard('p1', 'p1-c3'),
        knownCard('other', 'p1-c2'),
      ]);

      expect(count, 2);
    });

    test('ignores known ids of cards no longer in the lesson', () {
      final count = service.knownCardCount(lesson('p1'), [
        knownCard('p1', 'removed'),
      ]);

      expect(count, 0);
    });

    test('is 0 for a lesson with no cards', () {
      expect(service.knownCardCount(lesson('p1', cardCount: 0), const []), 0);
    });
  });
}
