import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/achievement/certificate.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/ui/screens/lesson/lesson_overview_screen.dart';
import 'package:traffic_law/ui/screens/shell/app_shell.dart';
import 'package:traffic_law/ui/widgets/roadmap_point_circle.dart';

import '../support/fake_attempt_store.dart';
import '../support/fake_certificate_store.dart';
import '../support/fake_progress_store.dart';
import '../support/fixtures.dart';

void main() {
  late int loads;
  late FakeProgressStore store;
  late FakeAttemptStore attemptStore;

  late FakeCertificateStore certificates;

  setUp(() {
    store = FakeProgressStore();
    attemptStore = FakeAttemptStore();
    certificates = FakeCertificateStore();
  });

  Future<void> pumpShell(WidgetTester tester) async {
    loads = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          store: store,
          attemptStore: attemptStore,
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
      Map<String, List<QuizAttempt>> attempts = const {},
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AppShell(
            store: store,
            attemptStore: attemptStore,
            certificateStore: certificates,
            progress: progress,
            attempts: attempts,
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
      // A quiz taken before still has its score.
      final again = find.text('Try again').evaluate().isNotEmpty;
      await tap(tester, find.text(again ? 'Try again' : 'Start quiz'));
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

    testWidgets('a passed quiz shows its badge, score and XP', (tester) async {
      await pumpPath(tester, [done('p1')]);
      await openTab(tester, 'Badges');
      expect(find.text('0 of 1 badges'), findsOneWidget);
      expect(find.text('Locked'), findsOneWidget);

      await openTab(tester, 'Home');
      await takeQuiz(tester, 'A');
      await openTab(tester, 'Badges');

      expect(find.text('1 of 1 badges'), findsOneWidget);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.text('75'), findsOneWidget); // 25 + 50
      expect(attemptStore.saved['quiz_1'], hasLength(1));
    });

    testWidgets('saved attempts bring back the badge and the quiz score', (
      tester,
    ) async {
      final quiz = buildQuiz(questionCount: 2);
      await pumpPath(
        tester,
        [done('p1'), done('p2')],
        null,
        {
          'quiz_1': [answerAll(quiz, correct: 2)],
        },
      );
      await openTab(tester, 'Badges');
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.text('75'), findsOneWidget);

      await openTab(tester, 'Home');
      await tap(tester, find.text('Quiz p2'));
      expect(find.text('Attempt 1. Passed'), findsOneWidget);
      expect(find.text('Earned on attempt 1 with 2 of 2'), findsOneWidget);
    });

    testWidgets('a quiz passed before attempts were kept has its badge', (
      tester,
    ) async {
      await pumpPath(tester, [done('p1'), done('p2')]);
      await openTab(tester, 'Badges');

      expect(find.text('1 of 1 badges'), findsOneWidget);
      expect(find.text('Earned'), findsOneWidget);
      await tap(tester, find.text('Quiz p2'));
      expect(find.text('Earned on 8/12/2026'), findsOneWidget);
    });

    testWidgets('a locked badge opens its quiz only once it is reached', (
      tester,
    ) async {
      await pumpPath(tester);
      await openTab(tester, 'Badges');
      await tap(tester, find.text('Quiz p2'));
      await tap(tester, find.text('Go to roadmap'));
      expect(selectedTab(tester), 0);

      await finishLesson(tester);
      await openTab(tester, 'Badges');
      await tap(tester, find.text('Quiz p2'));
      await tap(tester, find.text('Go to quiz'));
      expect(find.text('Start quiz'), findsOneWidget);
    });

    testWidgets('Review content works for a quiz opened from a badge', (
      tester,
    ) async {
      await pumpPath(tester, [done('p1')]);
      await openTab(tester, 'Badges');
      await tap(tester, find.text('Quiz p2'));
      await tap(tester, find.text('Go to quiz'));
      await tap(tester, find.text('Start quiz'));
      await tap(tester, find.text('B'));
      await tap(tester, find.text('Next'));
      await tap(tester, find.text('B'));
      await tap(tester, find.text('Finish'));
      await tap(tester, find.text('Review content'));

      final lessonPage = tester.widget<LessonOverviewScreen>(
        find.byType(LessonOverviewScreen),
      );
      expect(lessonPage.point.id, 'p1');

      await tap(tester, find.byType(BackButton));
      expect(find.text('Try again'), findsOneWidget);
      await tap(tester, find.byType(BackButton));
      expect(selectedTab(tester), 1);
      expect(find.text('0 of 1 badges'), findsOneWidget);
    });

    testWidgets('a failed attempt save tells the learner', (tester) async {
      attemptStore.broken = true;
      await pumpPath(tester, [done('p1')]);
      await takeQuiz(tester, 'A');

      expect(find.text('Could not save your progress.'), findsOneWidget);
    });

    testWidgets('the Badges tab shows the certificate after the exam', (
      tester,
    ) async {
      await pumpPath(tester, [done('p1'), done('p2')]);
      await openTab(tester, 'Badges');
      expect(find.text('Your name'), findsOneWidget);
      expect(find.text('Pass the final exam to get it.'), findsOneWidget);

      await openTab(tester, 'Home');
      await passExam(tester);
      await tap(tester, find.text('Continue'));
      await tap(tester, find.byType(BackButton));
      await openTab(tester, 'Badges');

      expect(find.text('Sok Dara'), findsOneWidget);
      expect(find.text('Your name'), findsNothing);
    });

    testWidgets('the Badges tab shows a saved certificate', (tester) async {
      final saved = Certificate(holderName: 'Sok', issuedAt: submittedAt);
      await pumpPath(tester, [done('p1'), done('p2')], saved);
      await openTab(tester, 'Badges');

      expect(find.text('Sok'), findsOneWidget);
    });
  });
}
