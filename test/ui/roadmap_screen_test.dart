import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/data/lesson_repository.dart';
import 'package:traffic_law/model/achievement/certificate.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/ui/screens/final_exam/final_exam_screen.dart';
import 'package:traffic_law/ui/screens/lesson/lesson_overview_screen.dart';
import 'package:traffic_law/ui/screens/quiz/dashboard/quiz_dashboard_screen.dart';
import 'package:traffic_law/ui/screens/roadmap/roadmap_screen.dart';
import 'package:traffic_law/ui/theme/theme.dart';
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

  group('tapping', () {
    Future<void> tapPoint(
      WidgetTester tester,
      String title,
      List<LearningProgress> progress,
    ) async {
      useScreen(tester, const Size(400, 1500));
      await pumpRoadmap(tester, () async => topics, progress);
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
    }

    LessonOverviewScreen overview(WidgetTester tester) =>
        tester.widget(find.byType(LessonOverviewScreen));

    testWidgets('an open lesson opens its overview', (tester) async {
      await tapPoint(tester, 'Lesson p1', const []);
      expect(overview(tester).point.id, 'p1');
    });

    testWidgets('a done lesson opens again, with its check', (tester) async {
      await tapPoint(tester, 'Lesson p1', [done('p1')]);
      expect(overview(tester).point.id, 'p1');
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('an open quiz opens its dashboard', (tester) async {
      final progress = [done('p1')];
      await tapPoint(tester, 'Quiz p2', progress);
      final screen = tester.widget<QuizDashboardScreen>(
        find.byType(QuizDashboardScreen),
      );
      expect(screen.point?.id, 'p2');
      expect(screen.quiz, same(screen.point?.quiz));
      expect(screen.progress, progress);
    });

    Future<void> failQuiz(WidgetTester tester) async {
      await tapPoint(tester, 'Quiz p2', [done('p1')]);
      await tester.tap(find.text('Start quiz'));
      await tester.pumpAndSettle();
      for (var i = 1; i <= 4; i++) {
        await tester.tap(find.text('B'));
        await tester.pump();
        await tester.tap(find.text(i == 4 ? 'Finish' : 'Next'));
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    testWidgets('Review content opens the lesson, back shows the quiz', (
      tester,
    ) async {
      await failQuiz(tester);
      await tester.tap(find.text('Review content'));
      await tester.pumpAndSettle();
      expect(overview(tester).point.id, 'p1');
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(QuizDashboardScreen), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    for (final gap in [0, 20, 100, 290]) {
      testWidgets('Review content tapped twice, $gap ms apart, opens it once', (
        tester,
      ) async {
        await failQuiz(tester);
        final button = tester.getCenter(find.text('Review content'));
        await tester.tapAt(button);
        if (gap > 0) {
          await tester.pump();
          await tester.pump(Duration(milliseconds: gap));
        }
        await tester.tapAt(button);
        await tester.pumpAndSettle();

        expect(
          find.byType(LessonOverviewScreen, skipOffstage: false),
          findsOneWidget,
        );
        expect(find.byType(LessonOverviewScreen), findsOneWidget);
      });
    }

    testWidgets('the final circle opens the exam page', (tester) async {
      await tapPoint(tester, 'Final certificate', [done('p1'), done('p2')]);
      expect(find.byType(FinalExamScreen), findsOneWidget);
    });

    for (final title in ['Quiz p2', 'Lesson p3', 'Final certificate']) {
      testWidgets('locked "$title" opens nothing', (tester) async {
        await tapPoint(tester, title, const []);
        expect(find.byType(RoadmapScreen), findsOneWidget);
      });
    }
  });

  group('travelling', () {
    final path = [
      for (final t in ['A', 'B'])
        LearningTopic(
          id: t,
          title: 'Topic $t',
          points: [for (var i = 1; i <= 15; i++) lesson('$t$i')],
        ),
    ];
    final ids = [for (final t in path) ...t.points.map((p) => p.id)];
    List<LearningProgress> doneFirst(int n) => ids.take(n).map(done).toList();

    Future<void> pumpPath(
      WidgetTester tester,
      List<LearningProgress> progress, {
      Certificate? certificate,
      bool reduceMotion = false,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduceMotion),
            child: RoadmapScreen(
              loadTopics: () async => path,
              progress: progress,
              certificate: certificate,
            ),
          ),
        ),
      );
    }

    double offset(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;

    // The screen is 700 high; the middle has room for a point above and below.
    void expectInMiddle(WidgetTester tester, String title) {
      final circle = find.widgetWithText(RoadmapPointCircle, title);
      expect(tester.getCenter(circle).dy, inInclusiveRange(250, 450));
    }

    final continueButton = find.text('Continue');

    testWidgets('a new learner starts at the top', (tester) async {
      useScreen(tester, const Size(400, 700));
      await pumpPath(tester, const []);
      await tester.pumpAndSettle();
      expect(offset(tester), 0);
      expect(continueButton, findsNothing);
    });

    for (final n in [5, 14, 15, 22, 28]) {
      testWidgets('with $n done, slides to the next step', (tester) async {
        useScreen(tester, const Size(400, 700));
        await pumpPath(tester, doneFirst(n));
        await tester.pumpAndSettle();
        expectInMiddle(tester, 'Lesson ${ids[n]}');
        expect(continueButton, findsNothing);
      });
    }

    testWidgets('all done: slides to the final certificate', (tester) async {
      useScreen(tester, const Size(400, 700));
      await pumpPath(tester, doneFirst(ids.length));
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.text('Final certificate')).dy,
        lessThan(700),
      );
      expect(offset(tester), greaterThan(0));
    });

    testWidgets('with the certificate: stays at the top, no button', (
      tester,
    ) async {
      useScreen(tester, const Size(400, 700));
      await pumpPath(
        tester,
        doneFirst(ids.length),
        certificate: Certificate(holderName: 'Dara', issuedAt: submittedAt),
      );
      await tester.pumpAndSettle();
      expect(offset(tester), 0);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(continueButton, findsNothing);
    });

    for (final dy in [900.0, -900.0]) {
      testWidgets('Continue shows once the next step is off screen, $dy', (
        tester,
      ) async {
        useScreen(tester, const Size(400, 700));
        await pumpPath(tester, doneFirst(14));
        await tester.pumpAndSettle();

        await tester.drag(find.byType(CustomScrollView), Offset(0, dy));
        await tester.pumpAndSettle();
        expect(continueButton, findsOneWidget);

        await tester.tap(continueButton);
        await tester.pumpAndSettle();
        expectInMiddle(tester, 'Lesson A15');
        expect(continueButton, findsNothing);
        expect(find.byType(LessonOverviewScreen), findsNothing);
      });
    }

    testWidgets('new progress does not move the page', (tester) async {
      useScreen(tester, const Size(400, 700));
      await pumpPath(tester, doneFirst(5));
      await tester.pumpAndSettle();
      final before = offset(tester);

      await pumpPath(tester, doneFirst(14));
      await tester.pumpAndSettle();
      expect(offset(tester), before);
      expect(continueButton, findsOneWidget);
    });

    testWidgets('reduce motion: jumps without a slide', (tester) async {
      useScreen(tester, const Size(400, 700));
      await pumpPath(tester, doneFirst(14), reduceMotion: true);
      await tester.pump();
      await tester.pump();
      expectInMiddle(tester, 'Lesson A15');
    });

    testWidgets('Continue does not cover the last circle', (tester) async {
      useScreen(tester, const Size(320, 700));
      await pumpPath(tester, const []);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -9000));
      await tester.pumpAndSettle();
      final last = find.widgetWithText(RoadmapPointCircle, 'Final certificate');
      expect(
        tester.getBottomLeft(last).dy,
        lessThanOrEqualTo(
          tester.getTopLeft(find.byType(FloatingActionButton)).dy,
        ),
      );
    });
  });

  testWidgets('the locked final circle is blue and keeps its lock', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RoadmapPointCircle(
            icon: Icons.workspace_premium_outlined,
            title: 'Final certificate',
            state: PointState.locked,
            color: AppTheme.primary,
          ),
        ),
      ),
    );

    final circle = tester.widget<Container>(
      find
          .ancestor(
            of: find.byIcon(Icons.workspace_premium_outlined),
            matching: find.byType(Container),
          )
          .first,
    );
    expect((circle.decoration! as BoxDecoration).color, AppTheme.primary);
    expect(find.byIcon(Icons.lock), findsOneWidget);
  });

  testWidgets('a screen reader reads the type and the title of a point', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpRoadmap(tester, () async => topics);

    final open = find.bySemanticsLabel('Lesson, open\nLesson p1');
    final locked = find.bySemanticsLabel('Quiz, locked\nQuiz p2');
    expect(tester.getSemantics(open), isSemantics(isButton: true));
    expect(tester.getSemantics(locked), isSemantics(isButton: false));
    handle.dispose();
  });
}
