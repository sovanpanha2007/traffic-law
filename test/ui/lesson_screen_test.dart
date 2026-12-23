import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning/known_card.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/lesson_card.dart';
import 'package:traffic_law/ui/screens/lesson/lesson_screen.dart';

import '../support/fixtures.dart';

Future<void> pumpLesson(
  WidgetTester tester,
  LessonPoint point, [
  List<KnownCard> known = const [],
]) {
  return tester.pumpWidget(
    MaterialApp(
      home: LessonScreen(point: point, known: known),
    ),
  );
}

void main() {
  testWidgets('front card shows article, title and body', (tester) async {
    await pumpLesson(tester, lesson('l1'));

    expect(find.text('Article 1'), findsOneWidget);
    expect(find.text('Card 1'), findsOneWidget);
    expect(find.text('Body 1'), findsOneWidget);
    expect(find.text('Card 2'), findsNothing);
  });

  testWidgets('Known N / M with no cards known', (tester) async {
    await pumpLesson(tester, lesson('l1'));

    expect(find.text('Known 0 / 3'), findsOneWidget);
  });

  testWidgets('Known N / M with some cards known, front is the first unknown', (
    tester,
  ) async {
    await pumpLesson(tester, lesson('l1'), [knownCard('l1', 'l1-c1')]);

    expect(find.text('Known 1 / 3'), findsOneWidget);
    expect(find.text('Card 2'), findsOneWidget);
  });

  testWidgets('a missing image shows the placeholder', (tester) async {
    final point = LessonPoint(
      id: 'l1',
      title: 'Lesson l1',
      cards: const [
        LessonCard(
          id: 'c1',
          title: 'Sign',
          body: 'Body',
          imagePath: 'assets/missing.png',
          article: 'Article 5',
        ),
      ],
    );
    await pumpLesson(tester, point);
    await tester.pump();

    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    expect(find.text('Sign'), findsOneWidget);
  });

  testWidgets('0 cards shows the message', (tester) async {
    await pumpLesson(tester, lesson('l1', cardCount: 0));

    expect(find.text('All cards known'), findsOneWidget);
    expect(find.text('Known 0 / 0'), findsOneWidget);
  });

  testWidgets('all cards known shows the message', (tester) async {
    final point = lesson('l1');
    await pumpLesson(tester, point, allKnown(point));

    expect(find.text('All cards known'), findsOneWidget);
    expect(find.text('Known 3 / 3'), findsOneWidget);
    expect(find.text('Card 1'), findsNothing);
  });

  testWidgets('Back pops the screen', (tester) async {
    final point = lesson('l1', cardCount: 0);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LessonScreen(point: point, known: const []),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('All cards known'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();

    expect(find.text('All cards known'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });
  Future<void> swipe(WidgetTester tester, Offset offset) async {
    await tester.drag(find.byType(Dismissible), offset);
    await tester.pumpAndSettle();
  }

  const know = Offset(-500, 0);
  const dontKnow = Offset(500, 0);

  testWidgets('swipe left marks the card known and shows the next', (
    tester,
  ) async {
    await pumpLesson(tester, lesson('l1'));

    await swipe(tester, know);

    expect(find.text('Known 1 / 3'), findsOneWidget);
    expect(find.text('Card 1'), findsNothing);
    expect(find.text('Card 2'), findsOneWidget);
  });

  testWidgets('swipe right sends the card to the back, count unchanged', (
    tester,
  ) async {
    await pumpLesson(tester, lesson('l1'));

    await swipe(tester, dontKnow);

    expect(find.text('Known 0 / 3'), findsOneWidget);
    expect(find.text('Card 2'), findsOneWidget);

    await swipe(tester, dontKnow);
    await swipe(tester, dontKnow);

    expect(find.text('Card 1'), findsOneWidget);
  });

  testWidgets('a card swiped right then left counts once', (tester) async {
    await pumpLesson(tester, lesson('l1', cardCount: 2));

    await swipe(tester, dontKnow);
    await swipe(tester, dontKnow);
    await swipe(tester, know);

    expect(find.text('Known 1 / 2'), findsOneWidget);
    expect(find.text('Card 2'), findsOneWidget);
  });

  testWidgets('a lone card swiped right stays on screen', (tester) async {
    await pumpLesson(tester, lesson('l1', cardCount: 1));

    await swipe(tester, dontKnow);

    expect(find.text('Card 1'), findsOneWidget);
    expect(find.text('Known 0 / 1'), findsOneWidget);
  });

  testWidgets('swiping the last card left shows All cards known', (
    tester,
  ) async {
    await pumpLesson(tester, lesson('l1', cardCount: 1));

    await swipe(tester, know);

    expect(find.text('All cards known'), findsOneWidget);
    expect(find.text('Known 1 / 1'), findsOneWidget);
  });
}
