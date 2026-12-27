import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/achievement/certificate.dart';
import 'package:traffic_law/model/achievement/user_badge.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/service/user_progress_service.dart';
import 'package:traffic_law/ui/screens/badges/badges_screen.dart';

import '../support/fixtures.dart';

const titles = [
  'Speed',
  'Right of way',
  'Parking',
  'Road signs',
  'Alcohol and drugs',
  'Helmets and seat belts',
  'Lights',
  'Accidents',
];

// 8 quizzes of 10 questions; the first `passed` ones have a badge.
Widget buildScreen({
  int passed = 0,
  Certificate? certificate,
  ValueChanged<QuizPoint>? onOpenQuiz,
  bool reached = true,
  VoidCallback? onOpenRoadmap,
}) {
  final points = <QuizPoint>[];
  final badges = <UserBadge>[];
  for (var i = 0; i < titles.length; i++) {
    var quiz = buildQuiz(id: 'quiz_$i', questionCount: 10);
    if (i < passed) {
      quiz = UserProgressService().recordAttempt(
        quiz,
        answerAll(quiz, correct: 9),
      );
      badges.add(
        UserBadge(
          quizId: quiz.id,
          attemptId: 'attempt_1',
          earnedAt: submittedAt,
        ),
      );
    }
    points.add(QuizPoint(id: 'point_$i', title: titles[i], quiz: quiz));
  }
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: BadgesScreen(
      points: points,
      badges: badges,
      certificate: certificate,
      onOpenQuiz: onOpenQuiz ?? (_) {},
      canOpenQuiz: (_) => reached,
      onOpenRoadmap: onOpenRoadmap ?? () {},
    ),
  );
}

void main() {
  testWidgets('shows XP and how many badges are earned', (tester) async {
    await tester.pumpWidget(buildScreen(passed: 3));

    expect(find.text('2625'), findsOneWidget); // 3 × 875
    expect(find.text('3 of 8 badges'), findsOneWidget);
    expect(find.byIcon(Icons.emoji_events), findsNWidgets(3));
    expect(find.text('9 of 10'), findsNWidgets(3));
    expect(find.text('Locked'), findsNWidgets(5));
  });

  testWidgets('a new learner sees 0 XP and only locked badges', (tester) async {
    await tester.pumpWidget(buildScreen());

    expect(find.text('0'), findsOneWidget);
    expect(find.text('0 of 8 badges'), findsOneWidget);
    expect(find.byIcon(Icons.emoji_events), findsNothing);
  });

  testWidgets('an earned badge shows its score and closes', (tester) async {
    await tester.pumpWidget(buildScreen(passed: 1));

    await tester.tap(find.text('Speed'));
    await tester.pumpAndSettle();
    expect(find.text('Speed Badge'), findsOneWidget);
    expect(find.text('Earned with 9 of 10 on 8/12/2026'), findsOneWidget);
    expect(find.text('Go to quiz'), findsNothing);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Speed Badge'), findsNothing);
  });

  testWidgets('a locked badge says how to earn it and opens its quiz', (
    tester,
  ) async {
    QuizPoint? opened;
    await tester.pumpWidget(
      buildScreen(passed: 1, onOpenQuiz: (point) => opened = point),
    );

    await tester.tap(find.text('Parking'));
    await tester.pumpAndSettle();
    expect(
      find.text('Get 8 of 10 right in this quiz to earn the badge.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Go to quiz'));
    await tester.pumpAndSettle();

    expect(opened?.title, 'Parking');
    expect(find.text('Parking Badge'), findsNothing);
  });

  testWidgets('a badge of a quiz not reached yet leads to the roadmap', (
    tester,
  ) async {
    QuizPoint? opened;
    var roadmapOpened = false;
    await tester.pumpWidget(
      buildScreen(
        reached: false,
        onOpenQuiz: (point) => opened = point,
        onOpenRoadmap: () => roadmapOpened = true,
      ),
    );

    await tester.tap(find.text('Parking'));
    await tester.pumpAndSettle();
    expect(
      find.text('Finish the steps before this quiz on the roadmap first.'),
      findsOneWidget,
    );
    expect(find.text('Go to quiz'), findsNothing);
    await tester.tap(find.text('Go to roadmap'));
    await tester.pumpAndSettle();

    expect(roadmapOpened, isTrue);
    expect(opened, isNull);
  });

  testWidgets('the certificate is locked, then shows the holder', (
    tester,
  ) async {
    const howTo = 'Pass 8 more quizzes, then the final exam.';
    await tester.pumpWidget(buildScreen());
    await tester.scrollUntilVisible(find.text(howTo), 200);
    expect(find.text(howTo), findsOneWidget);

    await tester.pumpWidget(
      buildScreen(
        passed: 8,
        certificate: Certificate(holderName: 'Dara', issuedAt: submittedAt),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dara'), findsOneWidget);
    expect(find.text('Your name'), findsNothing);
    expect(find.text(howTo), findsNothing);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(buildScreen(passed: 3));
    await tester.scrollUntilVisible(find.text('Speed'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speed'));
    await tester.pumpAndSettle();
    expect(find.text('Speed Badge'), findsOneWidget);
    await tester.ensureVisible(find.text('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Certificate'), 100);

    expect(tester.takeException(), isNull);
  });
}
