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

  group('isSignLesson', () {
    test('is true when every card has a picture', () {
      expect(lesson('p1', pictureCount: 3).isSignLesson, isTrue);
    });

    test('is false when some or no cards have a picture', () {
      expect(lesson('p1', pictureCount: 2).isSignLesson, isFalse);
      expect(lesson('p1').isSignLesson, isFalse);
    });

    test('is false with no cards', () {
      expect(lesson('p1', cardCount: 0).isSignLesson, isFalse);
    });
  });
}
