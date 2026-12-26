import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/lesson_card.dart';
import 'package:traffic_law/service/user_progress_service.dart';

import '../support/fixtures.dart';

void main() {
  final service = UserProgressService();

  group('startLessonRound', () {
    test('gives every card in law order', () {
      final stack = service.startLessonRound(lesson('p1'));

      expect(stack, ['p1-c1', 'p1-c2', 'p1-c3']);
    });

    test('puts the tapped card first, then all the others', () {
      final stack = service.startLessonRound(
        lesson('p1', cardCount: 5),
        startCardId: 'p1-c4',
      );

      expect(stack, ['p1-c4', 'p1-c1', 'p1-c2', 'p1-c3', 'p1-c5']);
    });

    test('is empty for a lesson with no cards', () {
      expect(service.startLessonRound(lesson('p1', cardCount: 0)), isEmpty);
    });

    test('throws for a start card not in the lesson', () {
      expect(
        () => service.startLessonRound(lesson('p1'), startCardId: 'p2-c1'),
        throwsArgumentError,
      );
    });

    test('throws on a duplicate card id', () {
      const card = LessonCard(id: 'c1', title: 'T', body: 'B', article: 'A');
      const point = LessonPoint(id: 'p1', title: 'L', cards: [card, card]);

      expect(() => service.startLessonRound(point), throwsArgumentError);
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
}
