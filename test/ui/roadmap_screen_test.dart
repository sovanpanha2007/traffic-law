import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/data/lesson_repository.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/ui/screens/roadmap/roadmap_screen.dart';
import 'package:traffic_law/ui/widgets/roadmap_point_tile.dart';

import '../support/fixtures.dart';

void main() {
  final topics = [
    LearningTopic(
      id: 't1',
      title: 'Topic 1',
      points: [
        lesson('p1'),
        QuizPoint(id: 'p2', title: 'Quiz p2', quiz: buildQuiz()),
      ],
    ),
    LearningTopic(id: 't2', title: 'Topic 2', points: [lesson('p3')]),
  ];

  Future<void> pumpRoadmap(
    WidgetTester tester,
    Future<List<LearningTopic>> Function() loadTopics,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: RoadmapScreen(loadTopics: loadTopics)),
    );
    await tester.pumpAndSettle();
  }

  // Tall enough to build every row of the list at once.
  void useScreen(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  List<RoadmapPointTile> tiles(WidgetTester tester) => tester
      .widgetList<RoadmapPointTile>(find.byType(RoadmapPointTile))
      .toList();

  testWidgets('shows topics and points in order, the certificate last', (
    tester,
  ) async {
    await pumpRoadmap(tester, () async => topics);

    expect(tiles(tester).map((t) => (t.title, t.label, t.icon)), [
      ('Lesson p1', 'Lesson', Icons.menu_book_outlined),
      ('Quiz p2', 'Quiz', Icons.quiz_outlined),
      ('Lesson p3', 'Lesson', Icons.menu_book_outlined),
      ('Final certificate', null, Icons.workspace_premium_outlined),
    ]);
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Topic 1'), lessThan(top('Lesson p1')));
    expect(top('Quiz p2'), lessThan(top('Topic 2')));
    expect(top('Topic 2'), lessThan(top('Lesson p3')));
  });

  testWidgets('shows a friendly message, Try again loads the topics', (
    tester,
  ) async {
    var broken = true;
    await pumpRoadmap(tester, () async {
      if (broken) throw const FormatException('bad json');
      return topics;
    });
    expect(find.text('Could not load the lessons.'), findsOneWidget);
    expect(find.textContaining('bad json'), findsNothing);

    broken = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load the lessons.'), findsNothing);
    expect(find.text('Topic 1'), findsOneWidget);
  });

  testWidgets('shows every real point, no title cut off on a small phone', (
    tester,
  ) async {
    useScreen(tester, const Size(320, 8000));
    final real = (await tester.runAsync(LessonRepository().loadTopics))!;
    await pumpRoadmap(tester, () async => real);

    expect(tiles(tester).map((t) => t.title), [
      for (final topic in real)
        for (final point in topic.points) point.title,
      'Final certificate',
    ]);
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      expect(text.maxLines, isNull);
      expect(text.overflow, isNull);
    }
    expect(tester.takeException(), isNull);
  });
}
