import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/lesson_card.dart';
import 'package:traffic_law/ui/screens/lesson/lesson_screen.dart';
import 'package:traffic_law/ui/theme/theme.dart';
import 'package:traffic_law/ui/widgets/lesson_card_view.dart';

import '../support/fixtures.dart';

Future<void> pumpLesson(
  WidgetTester tester,
  LessonPoint point, [
  List<LearningProgress> progress = const [],
  void Function(List<LearningProgress>)? onChanged,
]) {
  return tester.pumpWidget(
    MaterialApp(
      home: LessonScreen(
        point: point,
        progress: progress,
        onChanged: onChanged,
      ),
    ),
  );
}

// The pill text is " N / M" (leading space on purpose).
Finder pill(int known, int total) => find.text(' $known / $total');

void main() {
  testWidgets('front card shows article, title and body', (tester) async {
    await pumpLesson(tester, lesson('l1'));

    expect(find.text('Article 1'), findsOneWidget);
    expect(find.text('Card 1'), findsOneWidget);
    expect(find.text('Body 1'), findsOneWidget);
    // The next card waits behind the front one.
    expect(find.text('Card 2'), findsOneWidget);
  });

  testWidgets('Known N / M with no cards known', (tester) async {
    await pumpLesson(tester, lesson('l1'));

    expect(pill(0, 3), findsOneWidget);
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
    expect(pill(0, 0), findsOneWidget);
  });

  testWidgets('Back pops the screen', (tester) async {
    final point = lesson('l1', cardCount: 0);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => LessonScreen(point: point)),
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
    await tester.drag(find.byType(LessonCardView).last, offset);
    await tester.pumpAndSettle();
  }

  const know = Offset(-500, 0);
  const dontKnow = Offset(500, 0);

  testWidgets('swipe left marks the card known and shows the next', (
    tester,
  ) async {
    await pumpLesson(tester, lesson('l1'));

    await swipe(tester, know);

    expect(pill(1, 3), findsOneWidget);
    expect(find.text('Card 1'), findsNothing);
    expect(find.text('Card 2'), findsOneWidget);
  });

  testWidgets('swipe right sends the card to the back, count unchanged', (
    tester,
  ) async {
    await pumpLesson(tester, lesson('l1'));

    await swipe(tester, dontKnow);

    expect(pill(0, 3), findsOneWidget);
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

    expect(pill(1, 2), findsOneWidget);
    expect(find.text('Card 2'), findsOneWidget);
  });

  testWidgets('a lone card swiped right stays on screen', (tester) async {
    await pumpLesson(tester, lesson('l1', cardCount: 1));

    await swipe(tester, dontKnow);

    expect(find.text('Card 1'), findsOneWidget);
    expect(pill(0, 1), findsOneWidget);
  });

  testWidgets('swiping the last card left shows All cards known', (
    tester,
  ) async {
    await pumpLesson(tester, lesson('l1', cardCount: 1));

    await swipe(tester, know);

    expect(find.text('All cards known'), findsOneWidget);
    expect(pill(1, 1), findsOneWidget);
  });

  group('lesson done', () {
    testWidgets('reported once, only when the last card is swiped left', (
      tester,
    ) async {
      final reports = <List<LearningProgress>>[];
      await pumpLesson(
        tester,
        lesson('l1', cardCount: 2),
        const [],
        reports.add,
      );

      await swipe(tester, know);
      await swipe(tester, dontKnow);
      expect(reports, isEmpty);

      await swipe(tester, know);
      expect(reports.single.single.pointId, 'l1');
    });

    testWidgets('a lesson already done keeps one record', (tester) async {
      List<LearningProgress>? progress;
      await pumpLesson(tester, lesson('l1', cardCount: 1), [
        done('l1'),
      ], (p) => progress = p);

      await swipe(tester, know);

      expect(progress, hasLength(1));
    });
  });

  group('card follows the finger', () {
    Finder front() => find.byType(LessonCardView).last;

    // The first move only starts the drag; the card moves from the next one.
    Future<TestGesture> startDrag(WidgetTester tester, Offset side) async {
      final gesture = await tester.startGesture(tester.getCenter(front()));
      await gesture.moveBy(Offset(side.dx.sign * 40, 0));
      return gesture;
    }

    testWidgets('mid-drag the card moves and tilts, next card shows', (
      tester,
    ) async {
      await pumpLesson(tester, lesson('l1'));
      final start = tester.getCenter(find.text('Card 1'));

      final gesture = await startDrag(tester, know);
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump();

      expect(tester.getCenter(find.text('Card 1')).dx, lessThan(start.dx));
      final up = find.ancestor(
        of: find.text('Card 1'),
        matching: find.byType(Transform),
      );
      expect(
        tester
            .widgetList<Transform>(up)
            .any((t) => t.transform.storage[1] != 0),
        isTrue,
      );
      expect(find.text('Card 2'), findsOneWidget);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('let go too early: the card springs back, nothing changes', (
      tester,
    ) async {
      await pumpLesson(tester, lesson('l1'));
      final start = tester.getCenter(find.text('Card 1'));

      final gesture = await startDrag(tester, know);
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump();
      expect(tester.getCenter(find.text('Card 1')).dx, lessThan(start.dx));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.getCenter(find.text('Card 1')), start);
      expect(pill(0, 3), findsOneWidget);
    });

    testWidgets('dragged past 80 px the card leaves', (tester) async {
      await pumpLesson(tester, lesson('l1'));

      final gesture = await startDrag(tester, know);
      await gesture.moveBy(const Offset(-85, 0));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(pill(1, 3), findsOneWidget);
    });

    testWidgets('an up or down drag changes nothing', (tester) async {
      await pumpLesson(tester, lesson('l1'));
      final start = tester.getCenter(find.text('Card 1'));

      await swipe(tester, const Offset(0, -300));
      await swipe(tester, const Offset(0, 300));

      expect(tester.getCenter(find.text('Card 1')), start);
      expect(pill(0, 3), findsOneWidget);
    });

    Color cardColor(WidgetTester tester) =>
        tester.widget<LessonCardView>(front()).color;

    testWidgets('dragging left turns the card green, stronger when further', (
      tester,
    ) async {
      await pumpLesson(tester, lesson('l1'));
      expect(cardColor(tester), AppTheme.surface);

      final gesture = await startDrag(tester, know);
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump();
      final near = cardColor(tester);
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump();
      final far = cardColor(tester);

      expect(near.g, greaterThan(near.r));
      expect(far.g - far.r, greaterThan(near.g - near.r));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('dragging right turns the card red, spring back clears it', (
      tester,
    ) async {
      await pumpLesson(tester, lesson('l1'));

      final gesture = await startDrag(tester, dontKnow);
      await gesture.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(cardColor(tester).r, greaterThan(cardColor(tester).g));

      await gesture.up();
      await tester.pumpAndSettle();
      expect(cardColor(tester), AppTheme.surface);
    });
  });

  group("Know / Don't know buttons", () {
    testWidgets('Know marks the card known, same as a left swipe', (
      tester,
    ) async {
      await pumpLesson(tester, lesson('l1'));

      await tester.tap(find.text('Know'));
      await tester.pumpAndSettle();

      expect(pill(1, 3), findsOneWidget);
      expect(find.text('Card 1'), findsNothing);
      expect(find.text('Card 2'), findsOneWidget);
    });

    testWidgets("Don't know sends the card to the back, count unchanged", (
      tester,
    ) async {
      await pumpLesson(tester, lesson('l1'));

      await tester.tap(find.text("Don't know"));
      await tester.pumpAndSettle();

      expect(pill(0, 3), findsOneWidget);
      expect(find.text('Card 2'), findsOneWidget);
      await tester.tap(find.text("Don't know"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Don't know"));
      await tester.pumpAndSettle();
      expect(find.text('Card 1'), findsOneWidget);
    });

    testWidgets('Know on the last card records the lesson done', (
      tester,
    ) async {
      List<LearningProgress>? progress;
      await pumpLesson(
        tester,
        lesson('l1', cardCount: 1),
        const [],
        (p) => progress = p,
      );

      await tester.tap(find.text('Know'));
      await tester.pumpAndSettle();

      expect(find.text('All cards known'), findsOneWidget);
      expect(find.text('Know'), findsNothing);
      expect(find.text("Don't know"), findsNothing);
      expect(progress, hasLength(1));
    });

    testWidgets('Know is on the left, the side of its swipe', (tester) async {
      await pumpLesson(tester, lesson('l1'));

      expect(
        tester.getCenter(find.text('Know')).dx,
        lessThan(tester.getCenter(find.text("Don't know")).dx),
      );
    });

    testWidgets('a tap moves the card to its side before it counts', (
      tester,
    ) async {
      await pumpLesson(tester, lesson('l1'));
      final start = tester.getCenter(find.text('Card 1')).dx;

      await tester.tap(find.text('Know'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getCenter(find.text('Card 1')).dx, lessThan(start));
      expect(pill(0, 3), findsOneWidget);
      await tester.pumpAndSettle();
      expect(pill(1, 3), findsOneWidget);

      await tester.tap(find.text("Don't know"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getCenter(find.text('Card 2')).dx, greaterThan(start));
      await tester.pumpAndSettle();
      expect(pill(1, 3), findsOneWidget);
    });

    testWidgets('a second tap while the card is leaving is ignored', (
      tester,
    ) async {
      await pumpLesson(tester, lesson('l1'));

      await tester.tap(find.text('Know'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text("Don't know"));
      await tester.pumpAndSettle();

      expect(pill(1, 3), findsOneWidget);
    });

    testWidgets('a drag while a tapped card is leaving is ignored', (
      tester,
    ) async {
      await pumpLesson(tester, lesson('l1'));

      await tester.tap(find.text('Know'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      await tester.drag(find.byType(LessonCardView).last, dontKnow);
      await tester.pumpAndSettle();

      expect(pill(1, 3), findsOneWidget);
      expect(find.text('Card 2'), findsOneWidget);
    });

    testWidgets('a tap while the card springs back counts', (tester) async {
      await pumpLesson(tester, lesson('l1'));

      await tester.drag(find.byType(LessonCardView).last, const Offset(-60, 0));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Know'));
      await tester.pumpAndSettle();

      expect(pill(1, 3), findsOneWidget);
      expect(find.text('Card 1'), findsNothing);
    });

    testWidgets('no buttons with 0 cards', (tester) async {
      await pumpLesson(tester, lesson('l1', cardCount: 0));
      expect(find.text('Know'), findsNothing);
      expect(find.text("Don't know"), findsNothing);
    });
  });
}
