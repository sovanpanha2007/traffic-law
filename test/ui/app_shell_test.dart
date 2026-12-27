import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/achievement/certificate.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/ui/screens/shell/app_shell.dart';
import 'package:traffic_law/ui/widgets/roadmap_point_circle.dart';

import '../support/fake_certificate_store.dart';
import '../support/fake_progress_store.dart';
import '../support/fixtures.dart';

void main() {
  late int loads;
  late FakeProgressStore store;

  late FakeCertificateStore certificates;

  setUp(() {
    store = FakeProgressStore();
    certificates = FakeCertificateStore();
  });

  Future<void> pumpShell(WidgetTester tester) async {
    loads = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          store: store,
          certificateStore: certificates,
          loadTopics: () async {
            loads++;
            return [
              LearningTopic(
                id: 't1',
                title: 'Topic 1',
                points: [for (var i = 1; i <= 30; i++) lesson('p$i')],
              ),
            ];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  int selectedTab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  Finder inBar(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  // The text of the open tab, not the one in the bottom bar.
  Finder inBody(String text) =>
      find.descendant(of: find.byType(IndexedStack), matching: find.text(text));

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(inBar(label));
    await tester.pumpAndSettle();
  }

  testWidgets('opens on Home with the roadmap', (tester) async {
    await pumpShell(tester);

    expect(selectedTab(tester), 0);
    expect(inBody('Topic 1'), findsOneWidget);
    expect(inBody('Badges'), findsNothing);
  });

  testWidgets('tapping a tab selects it and shows its name', (tester) async {
    await pumpShell(tester);

    await openTab(tester, 'Badges');
    expect(selectedTab(tester), 1);
    expect(inBody('Badges'), findsOneWidget);
    expect(inBody('Topic 1'), findsNothing);

    await openTab(tester, 'Dashboard');
    expect(selectedTab(tester), 2);
    expect(inBody('Dashboard'), findsOneWidget);
    expect(inBody('Badges'), findsNothing);
  });

  testWidgets('the roadmap stays scrolled and loads once', (tester) async {
    await pumpShell(tester);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    double offset() =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;
    final before = offset();
    expect(before, greaterThan(0));

    await openTab(tester, 'Badges');
    await openTab(tester, 'Home');

    expect(offset(), before);
    expect(loads, 1);
  });

  group('progress on the roadmap', () {
    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    // p1 lesson with 2 cards, p2 quiz with 2 questions, p3 lesson.
    Future<void> pumpPath(
      WidgetTester tester, [
      List<LearningProgress> progress = const [],
      Certificate? certificate,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AppShell(
            store: store,
            certificateStore: certificates,
            progress: progress,
            certificate: certificate,
            loadTopics: () async => [
              LearningTopic(
                id: 't1',
                title: 'Topic 1',
                points: [
                  lesson('p1', cardCount: 2),
                  QuizPoint(
                    id: 'p2',
                    title: 'Quiz p2',
                    quiz: buildQuiz(questionCount: 2),
                  ),
                  lesson('p3'),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> finishLesson(WidgetTester tester) async {
      await tap(tester, find.text('Lesson p1'));
      await tap(tester, find.text('Card 1'));
      await tap(tester, find.text('Know'));
      await tap(tester, find.text('Know'));
      await tap(tester, find.text('Back'));
      await tap(tester, find.byType(BackButton));
    }

    // Option A is right, B is wrong.
    Future<void> takeQuiz(WidgetTester tester, String option) async {
      await tap(tester, find.text('Quiz p2'));
      await tap(tester, find.text('Start quiz'));
      await tap(tester, find.text(option));
      await tap(tester, find.text('Next'));
      await tap(tester, find.text(option));
      await tap(tester, find.text('Finish'));
      await tap(tester, find.text(option == 'A' ? 'Continue' : 'View board'));
      await tap(tester, find.byType(BackButton));
    }

    Map<String, PointState> states(WidgetTester tester) => {
      for (final circle in tester.widgetList<RoadmapPointCircle>(
        find.byType(RoadmapPointCircle, skipOffstage: false),
      ))
        if (circle.type != null) circle.title: circle.state,
    };

    testWidgets('a finished lesson is done and opens its quiz', (tester) async {
      await pumpPath(tester);
      await finishLesson(tester);

      expect(states(tester), {
        'Lesson p1': PointState.done,
        'Quiz p2': PointState.open,
        'Lesson p3': PointState.locked,
      });
    });

    testWidgets('starts with the saved progress', (tester) async {
      await pumpPath(tester, [done('p1')]);

      expect(states(tester)['Lesson p1'], PointState.done);
      expect(states(tester)['Quiz p2'], PointState.open);
    });

    testWidgets('saves a finished lesson, then the passed quiz too', (
      tester,
    ) async {
      await pumpPath(tester);
      expect(store.saved, isEmpty);

      await finishLesson(tester);
      expect(store.saved.map((p) => p.pointId), ['p1']);

      await takeQuiz(tester, 'A');
      expect(store.saved.map((p) => p.pointId), ['p1', 'p2']);
    });

    testWidgets('a failed save tells the learner, the next one saves all', (
      tester,
    ) async {
      store.broken = true;
      await pumpPath(tester);
      await finishLesson(tester);

      expect(find.text('Could not save your progress.'), findsOneWidget);
      expect(states(tester)['Lesson p1'], PointState.done);

      store.broken = false;
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await takeQuiz(tester, 'A');
      expect(store.saved.map((p) => p.pointId), ['p1', 'p2']);
    });

    testWidgets('a failed quiz keeps the next lesson locked, a pass opens it', (
      tester,
    ) async {
      await pumpPath(tester);
      await finishLesson(tester);

      await takeQuiz(tester, 'B');
      expect(states(tester)['Quiz p2'], PointState.open);
      expect(states(tester)['Lesson p3'], PointState.locked);

      await takeQuiz(tester, 'A');
      expect(states(tester), {
        'Lesson p1': PointState.done,
        'Quiz p2': PointState.done,
        'Lesson p3': PointState.open,
      });
    });

    PointState finalState(WidgetTester tester) => tester
        .widgetList<RoadmapPointCircle>(
          find.byType(RoadmapPointCircle, skipOffstage: false),
        )
        .last
        .state;

    // The last circle can be below the screen.
    Future<void> openFinal(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Final certificate'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Final certificate'));
    }

    Future<void> passExam(WidgetTester tester) async {
      await openFinal(tester);
      await tester.enterText(find.byType(TextField), 'Sok Dara');
      await tap(tester, find.text('Start exam'));
      await tap(tester, find.text('A'));
      await tap(tester, find.text('Next'));
      await tap(tester, find.text('A'));
      await tap(tester, find.text('Submit'));
      await tap(tester, find.widgetWithText(TextButton, 'Submit'));
    }

    testWidgets('a passed exam saves the certificate at once', (tester) async {
      await pumpPath(tester, [done('p1'), done('p2')]);
      expect(finalState(tester), PointState.open);

      await passExam(tester);
      expect(find.text('Exam result'), findsOneWidget);
      expect(certificates.saved?.holderName, 'Sok Dara');

      await tap(tester, find.text('Continue'));
      expect(find.text('Sok Dara'), findsOneWidget);
      await tap(tester, find.byType(BackButton));
      expect(finalState(tester), PointState.done);

      await openFinal(tester);
      expect(find.text('Sok Dara'), findsOneWidget);
      expect(find.text('Start exam'), findsNothing);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('a saved certificate opens, also with a new quiz to do', (
      tester,
    ) async {
      final saved = Certificate(holderName: 'Sok', issuedAt: submittedAt);
      await pumpPath(tester, [done('p1')], saved);
      expect(finalState(tester), PointState.done);

      await openFinal(tester);
      expect(find.text('Sok'), findsOneWidget);
      expect(find.text('Start exam'), findsNothing);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('a certificate that was not saved is saved on the next open', (
      tester,
    ) async {
      certificates.broken = true;
      await pumpPath(tester, [done('p1'), done('p2')]);
      await passExam(tester);
      await tap(tester, find.text('Continue'));
      expect(
        find.textContaining('Could not save your certificate.'),
        findsOneWidget,
      );
      await tap(tester, find.byType(BackButton));

      certificates.broken = false;
      await openFinal(tester);
      expect(certificates.saved?.holderName, 'Sok Dara');
      expect(find.text('Try again'), findsNothing);
    });
  });
}
