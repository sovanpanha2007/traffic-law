import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/ui/screens/lesson/lesson_overview_screen.dart';
import 'package:traffic_law/ui/widgets/lesson_card_tile.dart';
import 'package:traffic_law/ui/widgets/lesson_card_view.dart';
import 'package:traffic_law/ui/widgets/sign_card_tile.dart';

import '../support/fixtures.dart';

void main() {
  late List<LearningProgress> progress;

  Future<void> pumpOverview(
    WidgetTester tester,
    LessonPoint point, [
    List<LearningProgress> startProgress = const [],
  ]) {
    progress = startProgress;
    return tester.pumpWidget(
      MaterialApp(
        home: LessonOverviewScreen(
          point: point,
          progress: startProgress,
          onChanged: (p) => progress = p,
        ),
      ),
    );
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final check = find.byIcon(Icons.check_circle);

  String frontCard(WidgetTester tester) => tester
      .widget<LessonCardView>(find.byType(LessonCardView).last)
      .card
      .title;

  testWidgets('lists every card, no check before the lesson is finished', (
    tester,
  ) async {
    await pumpOverview(tester, lesson('l1'), [done('other')]);

    expect(find.text('Lesson l1'), findsOneWidget);
    expect(find.byType(LessonCardTile), findsNWidgets(3));
    expect(find.text('Body 1'), findsOneWidget);
    expect(check, findsNothing);
  });

  testWidgets('0 cards shows a message', (tester) async {
    await pumpOverview(tester, lesson('l1', cardCount: 0));

    expect(find.text('No cards yet'), findsOneWidget);
  });

  testWidgets('starts at the tapped card; all cards known shows the check', (
    tester,
  ) async {
    await pumpOverview(tester, lesson('l1', cardCount: 2));

    await tap(tester, find.text('Card 2'));
    expect(frontCard(tester), 'Card 2');
    await tap(tester, find.text('Know'));
    expect(frontCard(tester), 'Card 1');
    await tap(tester, find.text('Know'));
    await tap(tester, find.text('Back'));

    expect(check, findsOneWidget);
    expect(progress.single.pointId, 'l1');
  });

  testWidgets('leaving halfway records nothing, the round starts over', (
    tester,
  ) async {
    await pumpOverview(tester, lesson('l1'));

    await tap(tester, find.text('Card 1'));
    await tap(tester, find.text('Know'));
    expect(find.text(' 1 / 3'), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    expect(check, findsNothing);
    expect(progress, isEmpty);

    await tap(tester, find.text('Card 1'));
    expect(find.text(' 0 / 3'), findsOneWidget);
    expect(frontCard(tester), 'Card 1');
  });

  testWidgets('review of a finished lesson keeps the check and one record', (
    tester,
  ) async {
    await pumpOverview(tester, lesson('l1', cardCount: 2), [done('l1')]);
    expect(check, findsOneWidget);

    await tap(tester, find.text('Card 2'));
    expect(find.text(' 0 / 2'), findsOneWidget);
    await tap(tester, find.text('Know'));
    await tap(tester, find.text('Know'));
    await tap(tester, find.text('Back'));

    expect(check, findsOneWidget);
    expect(progress, hasLength(1));
  });

  testWidgets('sign lesson shows a grid, 3 per row, without names', (
    tester,
  ) async {
    await pumpOverview(tester, lesson('l1', cardCount: 4, pictureCount: 4));

    final tiles = find.byType(SignCardTile);
    expect(tiles, findsNWidgets(4));
    expect(find.byType(LessonCardTile), findsNothing);
    expect(find.text('Card 1'), findsNothing);

    final first = tester.getTopLeft(tiles.at(0));
    expect(tester.getTopLeft(tiles.at(2)).dy, first.dy);
    expect(tester.getTopLeft(tiles.at(3)).dy, greaterThan(first.dy));
    expect(tester.getTopLeft(tiles.at(3)).dx, first.dx);
  });

  testWidgets('pictures on some cards only still shows the list', (
    tester,
  ) async {
    await pumpOverview(tester, lesson('l1', pictureCount: 2));

    expect(find.byType(LessonCardTile), findsNWidgets(3));
    expect(find.byType(SignCardTile), findsNothing);
  });

  testWidgets('sign lesson starts at the tapped sign and shows the check', (
    tester,
  ) async {
    await pumpOverview(tester, lesson('l1', cardCount: 2, pictureCount: 2));

    await tap(tester, find.byType(SignCardTile).at(1));
    expect(frontCard(tester), 'Card 2');
    await tap(tester, find.text('Know'));
    expect(frontCard(tester), 'Card 1');
    await tap(tester, find.text('Know'));
    await tap(tester, find.text('Back'));

    expect(check, findsOneWidget);
    expect(progress.single.pointId, 'l1');
  });

  testWidgets('screen reader reads the sign name as a button', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpOverview(tester, lesson('l1', pictureCount: 3));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Card 1')),
      isSemantics(label: 'Card 1', isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });
}
