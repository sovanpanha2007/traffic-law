import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/main.dart';
import 'package:traffic_law/service/user_progress_service.dart';
import 'package:traffic_law/ui/screens/quiz/dashboard/quiz_dashboard_screen.dart';
import 'package:traffic_law/ui/screens/quiz/review/review_screen.dart';
import 'package:traffic_law/ui/theme/theme.dart';
import 'package:traffic_law/ui/widgets/wrong_answer_tile.dart';

import '../support/fixtures.dart';

void main() {
  testWidgets('finishing a quiz adds an attempt on the dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(MainApp(quiz: buildQuiz(questionCount: 2)));
    expect(find.text('Attempts: 0'), findsOneWidget);

    await tester.tap(find.text('Attempt Quiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A'));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.tap(find.text('A'));
    await tester.pump();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Traffic Law Badge'), findsOneWidget);
    await tester.tap(find.text('Receive badge'));
    await tester.pumpAndSettle();

    expect(find.text('Traffic Law Quiz'), findsOneWidget);
    expect(find.text('Attempts: 1'), findsOneWidget);
    expect(find.text('Badge earned'), findsOneWidget);
  });

  testWidgets('failing a quiz returns to the dashboard without a badge', (
    tester,
  ) async {
    await tester.pumpWidget(MainApp(quiz: buildQuiz(questionCount: 2)));

    await tester.tap(find.text('Attempt Quiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B'));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.tap(find.text('B'));
    await tester.pump();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Failed'), findsOneWidget);
    await tester.tap(find.text('View board'));
    await tester.pumpAndSettle();

    expect(find.text('Traffic Law Quiz'), findsOneWidget);
    expect(find.text('Attempts: 1'), findsOneWidget);
    expect(find.text('Badge earned'), findsNothing);
  });

  testWidgets('a wrong answer is listed on a white tile with a red border', (
    tester,
  ) async {
    var quiz = buildQuiz();
    quiz = UserProgressService().recordAttempt(
      quiz,
      answerAll(quiz, correct: 3),
    );

    await tester.pumpWidget(MaterialApp(home: QuizDashboardScreen(quiz: quiz)));

    final tile = find.byType(WrongAnswerTile);
    final container = tester.widget<Container>(
      find.descendant(of: tile, matching: find.byType(Container)),
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.color, AppTheme.background);
    expect(decoration.border, Border.all(color: AppTheme.wrong));
    expect(decoration.borderRadius, BorderRadius.circular(12));
    final inkWell = tester.widget<InkWell>(
      find.descendant(of: tile, matching: find.byType(InkWell)),
    );
    expect(inkWell.borderRadius, BorderRadius.circular(12));
    expect(
      find.descendant(of: tile, matching: find.byIcon(Icons.cancel)),
      findsOneWidget,
    );
  });

  testWidgets('quitting a quiz returns to the dashboard without an attempt', (
    tester,
  ) async {
    await tester.pumpWidget(MainApp(quiz: buildQuiz(questionCount: 2)));

    await tester.tap(find.text('Attempt Quiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quit'));
    await tester.pumpAndSettle();

    expect(find.text('Traffic Law Quiz'), findsOneWidget);
    expect(find.text('Attempts: 0'), findsOneWidget);
  });

  testWidgets('shows no stats or wrong answers before any attempt', (
    tester,
  ) async {
    await tester.pumpWidget(MainApp(quiz: buildQuiz()));

    expect(find.text('No results yet'), findsOneWidget);
    expect(find.text('Wrong Answers'), findsNothing);
  });

  testWidgets('shows only the latest attempt and reviews a wrong question', (
    tester,
  ) async {
    final service = UserProgressService();
    var quiz = buildQuiz();
    quiz = service.recordAttempt(
      quiz,
      answerAll(quiz, correct: 4, attemptId: 'attempt_1'),
    );
    quiz = service.recordAttempt(
      quiz,
      answerAll(quiz, correct: 1, attemptId: 'attempt_2'),
    );

    await tester.pumpWidget(MaterialApp(home: QuizDashboardScreen(quiz: quiz)));

    expect(find.text('Attempts: 2'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('XP earned'), findsOneWidget);
    expect(find.text('Correct answers'), findsOneWidget);
    expect(find.text('Wrong answers'), findsOneWidget);
    expect(find.text('Wrong Answers'), findsOneWidget);
    expect(find.text('Question 1'), findsNothing);
    expect(find.text('Question 2'), findsOneWidget);
    expect(find.text('Question 3'), findsOneWidget);
    expect(find.text('Question 4'), findsOneWidget);
    expect(find.text('review'), findsNWidgets(3));

    await tester.tap(find.text('review').first);
    await tester.pumpAndSettle();

    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(find.text('Question 2'), findsOneWidget);
    expect(find.text('Explanation 2'), findsOneWidget);
  });

  testWidgets('lists unanswered questions as wrong when time ran out', (
    tester,
  ) async {
    final service = UserProgressService();
    var quiz = buildQuiz();
    var attempt = service.startAttempt(
      attemptId: 'attempt_1',
      quiz: quiz,
      startedAt: startedAt,
    );
    attempt = service.submitAnswer(
      quiz: quiz,
      attempt: attempt,
      questionId: 'q1',
      optionId: 'a',
      answeredAt: startedAt,
    );
    attempt = service.submitAnswer(
      quiz: quiz,
      attempt: attempt,
      questionId: 'q2',
      optionId: 'b',
      answeredAt: startedAt,
    );
    attempt = service.submitQuiz(
      quiz: quiz,
      attempt: attempt,
      submittedAt: startedAt.add(quiz.timeLimit),
    );
    quiz = service.recordAttempt(quiz, attempt);

    await tester.pumpWidget(MaterialApp(home: QuizDashboardScreen(quiz: quiz)));

    expect(find.text('Attempts: 1'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('Question 1'), findsNothing);
    expect(find.text('Question 2'), findsOneWidget);
    expect(find.text('Question 3'), findsOneWidget);
    expect(find.text('Question 4'), findsOneWidget);
    expect(find.text('review'), findsNWidgets(3));

    await tester.tap(find.text('review').at(1));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(find.text('Question 3'), findsOneWidget);
    expect(find.text('Not answered'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsNothing);
  });

  testWidgets('says there are no wrong answers after a perfect attempt', (
    tester,
  ) async {
    var quiz = buildQuiz();
    quiz = UserProgressService().recordAttempt(
      quiz,
      answerAll(quiz, correct: 4),
    );

    await tester.pumpWidget(MaterialApp(home: QuizDashboardScreen(quiz: quiz)));

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('No wrong answers'), findsOneWidget);
    expect(find.text('review'), findsNothing);
  });
}
