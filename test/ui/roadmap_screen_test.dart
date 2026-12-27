import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/data/lesson_repository.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/ui/screens/roadmap/roadmap_screen.dart';
import 'package:traffic_law/ui/widgets/roadmap_point_circle.dart';
import 'package:traffic_law/ui/widgets/topic_divider.dart';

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
    LearningTopic(
      id: 't2',
      title: 'Topic 2',
      points: [lesson('p3', pictureCount: 3)],
    ),
  ];

  Future<void> pumpRoadmap(
    WidgetTester tester,
    Future<List<LearningTopic>> Function() loadTopics, [
    List<LearningProgress> progress = const [],
  ]) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RoadmapScreen(loadTopics: loadTopics, progress: progress),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Tall enough to build every row of the list at once.
  void useScreen(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  List<RoadmapPointCircle> circles(WidgetTester tester) => tester
      .widgetList<RoadmapPointCircle>(find.byType(RoadmapPointCircle))
      .toList();

  Finder topicName(String title) => find.widgetWithText(TopicDivider, title);

  testWidgets('shows topics and points in order, the certificate last', (
    tester,
  ) async {
    await pumpRoadmap(tester, () async => topics);

    expect(circles(tester).map((t) => (t.title, t.type, t.icon)), [
      ('Lesson p1', 'Lesson', Icons.menu_book_outlined),
      ('Quiz p2', 'Quiz', Icons.quiz_outlined),
      ('Lesson p3', 'Lesson', Icons.traffic_outlined),
      ('Final certificate', null, Icons.workspace_premium_outlined),
    ]);
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Topic 1'), lessThan(top('Lesson p1')));
    expect(top('Quiz p2'), lessThan(top('Topic 2')));
    expect(top('Topic 2'), lessThan(top('Lesson p3')));
  });

  testWidgets('the path goes left, middle, right, middle in every topic', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 3000));
    await pumpRoadmap(
      tester,
      () async => [
        for (final t in ['A', 'B'])
          LearningTopic(
            id: t,
            title: 'Topic $t',
            points: [for (var i = 1; i <= 5; i++) lesson('$t$i')],
          ),
      ],
    );
    double x(String title) => tester.getCenter(find.text(title)).dx;
    for (final t in ['A', 'B']) {
      expect(x('Lesson ${t}1'), lessThan(200));
      expect(x('Lesson ${t}2'), 200);
      expect(x('Lesson ${t}3'), greaterThan(200));
      expect(x('Lesson ${t}4'), 200);
      expect(x('Lesson ${t}5'), x('Lesson ${t}1'));
    }
    expect(x('Final certificate'), 200);
  });

  testWidgets('an arrow joins each point to the next one in its topic', (
    tester,
  ) async {
    await pumpRoadmap(
      tester,
      () async => [
        LearningTopic(
          id: 't1',
          title: 'Topic 1',
          points: [lesson('p1'), lesson('p2')],
        ),
        LearningTopic(id: 't2', title: 'Topic 2', points: [lesson('p3')]),
      ],
    );
    final arrow = find.byWidgetPredicate(
      (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_ArrowPainter',
    );
    expect(arrow, findsOneWidget); // none between the topics

    final left = tester.getTopLeft(arrow).dx;
    double x(String title) => tester.getCenter(find.text(title)).dx - left;
    expect(
      arrow,
      paints
        ..line(p1: Offset(x('Lesson p1'), 4), p2: Offset(x('Lesson p2'), 36)),
    );
    final box = tester.getRect(arrow);
    expect(
      box.top,
      greaterThanOrEqualTo(tester.getRect(find.text('Lesson p1')).bottom),
    );
  });

  testWidgets('the topic name stays at the top until the next one comes', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 600));
    await pumpRoadmap(
      tester,
      () async => [
        for (final t in ['A', 'B'])
          LearningTopic(
            id: t,
            title: 'Topic $t',
            points: [for (var i = 1; i <= 20; i++) lesson('$t$i')],
          ),
      ],
    );
    double top(String t) => tester.getTopLeft(topicName(t)).dy;
    expect(top('Topic A'), greaterThan(0));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Traffic Law KH'), findsNothing);
    expect(top('Topic A'), 0);

    await tester.scrollUntilVisible(find.text('Lesson B15'), 300);
    await tester.pumpAndSettle();
    expect(topicName('Topic A'), findsNothing);
    expect(top('Topic B'), 0);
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

  for (final textScale in [1.0, 1.5]) {
    testWidgets('shows every real point on a small phone, text x$textScale', (
      tester,
    ) async {
      useScreen(tester, const Size(320, 20000));
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final real = (await tester.runAsync(LessonRepository().loadTopics))!;
      await pumpRoadmap(tester, () async => real);

      expect(circles(tester).map((c) => c.title), [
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

  group('states', () {
    // The states of p1 lesson, p2 quiz, p3 lesson and the certificate.
    Future<void> expectStates(
      WidgetTester tester,
      List<LearningProgress> progress,
      List<PointState> states,
    ) async {
      useScreen(tester, const Size(400, 1500));
      await pumpRoadmap(tester, () async => topics, progress);

      expect(circles(tester).map((c) => c.state), states);
      int count(PointState state) => states.where((s) => s == state).length;
      expect(find.byIcon(Icons.check), findsNWidgets(count(PointState.done)));
      expect(find.byIcon(Icons.lock), findsNWidgets(count(PointState.locked)));
    }

    const isDone = PointState.done;
    const isOpen = PointState.open;
    const isLocked = PointState.locked;

    testWidgets('no progress: only the first point is open', (tester) async {
      await expectStates(tester, const [], [
        isOpen,
        isLocked,
        isLocked,
        isLocked,
      ]);
    });

    testWidgets('a finished lesson opens its quiz', (tester) async {
      await expectStates(
        tester,
        [done('p1')],
        [isDone, isOpen, isLocked, isLocked],
      );
    });

    testWidgets('the last quiz opens the next topic and the certificate', (
      tester,
    ) async {
      await expectStates(
        tester,
        [done('p1'), done('p2')],
        [isDone, isDone, isOpen, isOpen],
      );
    });
  });

  testWidgets('a screen reader reads the type and the title of a point', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpRoadmap(tester, () async => topics);

    expect(find.bySemanticsLabel('Lesson, open\nLesson p1'), findsOneWidget);
    expect(find.bySemanticsLabel('Quiz, locked\nQuiz p2'), findsOneWidget);
    handle.dispose();
  });
}
