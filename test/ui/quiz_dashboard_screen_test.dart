import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/service/user_progress_service.dart';
import 'package:traffic_law/ui/screens/quiz/dashboard/quiz_dashboard_screen.dart';
import 'package:traffic_law/ui/screens/quiz/review/review_screen.dart';
import 'package:traffic_law/ui/widgets/app_button.dart';
import 'package:traffic_law/ui/widgets/badge_image.dart';

import '../support/fixtures.dart';

Future<void> openFailedQuiz(
  WidgetTester tester, {
  required int correct,
  int questionCount = 4,
}) {
  var quiz = buildQuiz(questionCount: questionCount);
  quiz = UserProgressService().recordAttempt(
    quiz,
    answerAll(quiz, correct: correct, attemptId: 'attempt_0'),
  );
  return tester.pumpWidget(MaterialApp(home: QuizDashboardScreen(quiz: quiz)));
}

// Opens a failed quiz on the roadmap, one lesson done; returns every reported list.
Future<List<List<LearningProgress>>> openQuizPoint(WidgetTester tester) async {
  var quiz = buildQuiz();
  quiz = UserProgressService().recordAttempt(
    quiz,
    answerAll(quiz, correct: 0, attemptId: 'attempt_0'),
  );
  final reports = <List<LearningProgress>>[];
  await tester.pumpWidget(
    MaterialApp(
      home: QuizDashboardScreen(
        quiz: quiz,
        point: QuizPoint(id: 'quiz-point', title: 'Quiz', quiz: quiz),
        progress: [done('lesson-point')],
        onChanged: reports.add,
      ),
    ),
  );
  return reports;
}

Future<void> markReviewed(WidgetTester tester, String question) async {
  await tester.tap(find.text(question));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Mark as reviewed'));
  await tester.pumpAndSettle();
}

// Retakes the 4 question quiz with the same option every time: A passes, B fails.
Future<void> takeQuiz(
  WidgetTester tester,
  String option, {
  bool leave = true,
}) async {
  await tester.tap(find.text('Try again'));
  await tester.pumpAndSettle();
  for (var i = 1; i <= 4; i++) {
    await tester.tap(find.text(option));
    await tester.pump();
    await tester.tap(find.text(i == 4 ? 'Finish' : 'Next'));
    await tester.pump();
  }
  await tester.pumpAndSettle();
  if (!leave) return;
  await tester.tap(find.text(option == 'A' ? 'Continue' : 'View board'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('finishing a quiz adds an attempt on the dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: QuizDashboardScreen(quiz: buildQuiz(questionCount: 2))),
    );
    expect(find.text('2 questions'), findsOneWidget);

    await tester.tap(find.text('Start quiz'));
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
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Traffic Law Quiz'), findsOneWidget);
    expect(find.text('2 of 2'), findsOneWidget);
    expect(find.text('Attempt 1. Passed'), findsOneWidget);
    expect(find.text('Earned on attempt 1 with 2 of 2'), findsOneWidget);
    expect(find.byType(BadgeImage), findsOneWidget);
  });

  testWidgets('failing a quiz returns to the dashboard without a badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: QuizDashboardScreen(quiz: buildQuiz(questionCount: 2))),
    );

    await tester.tap(find.text('Start quiz'));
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
    expect(find.text('0 of 2'), findsOneWidget);
    expect(find.byType(BadgeImage), findsNothing);
  });

  testWidgets('quitting a quiz returns to the dashboard without an attempt', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: QuizDashboardScreen(quiz: buildQuiz(questionCount: 2))),
    );

    await tester.tap(find.text('Start quiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quit'));
    await tester.pumpAndSettle();

    expect(find.text('Traffic Law Quiz'), findsOneWidget);
    expect(find.text('Start quiz'), findsOneWidget);
  });

  testWidgets('a failed retry keeps the badge and the attempt it came from', (
    tester,
  ) async {
    await openFailedQuiz(tester, correct: 3);
    expect(find.byType(BadgeImage), findsNothing);

    // Attempt 2 passes, attempt 3 fails, attempt 4 passes again.
    await takeQuiz(tester, 'A');
    expect(find.text('4 of 4'), findsOneWidget);
    expect(find.text('Attempt 2. Passed'), findsOneWidget);
    expect(find.text('Earned on attempt 2 with 4 of 4'), findsOneWidget);

    await takeQuiz(tester, 'B');
    expect(find.text('0 of 4'), findsOneWidget);
    expect(find.text('Attempt 3. Below the 4 needed to pass.'), findsOneWidget);
    expect(find.text('4 left'), findsOneWidget);
    expect(find.text('Earned on attempt 2 with 4 of 4'), findsOneWidget);

    await takeQuiz(tester, 'A');
    expect(find.text('Attempt 4. Passed'), findsOneWidget);
    expect(find.text('Earned on attempt 2 with 4 of 4'), findsOneWidget);
  });

  testWidgets('leaving the pass screen with system back keeps the badge', (
    tester,
  ) async {
    await openFailedQuiz(tester, correct: 3);

    await takeQuiz(tester, 'A', leave: false);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(BadgeImage), findsOneWidget);
    expect(find.text('Earned on attempt 2 with 4 of 4'), findsOneWidget);
  });

  testWidgets('before any attempt it explains the quiz', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QuizDashboardScreen(quiz: buildQuiz(questionCount: 10)),
      ),
    );

    expect(find.text('10 questions'), findsOneWidget);
    expect(
      find.text('You have 10 minutes. Get 8 right to pass.'),
      findsOneWidget,
    );
    expect(find.text('Questions to review'), findsNothing);
  });

  testWidgets('shows only the latest attempt', (tester) async {
    final service = UserProgressService();
    var quiz = buildQuiz();
    quiz = service.recordAttempt(quiz, answerAll(quiz, correct: 4));
    quiz = service.recordAttempt(
      quiz,
      answerAll(quiz, correct: 1, attemptId: 'attempt_2'),
    );

    await tester.pumpWidget(MaterialApp(home: QuizDashboardScreen(quiz: quiz)));

    expect(find.text('1 of 4'), findsOneWidget);
    expect(find.text('Not passed yet. You need 4 to pass.'), findsOneWidget);
    expect(find.text('3 left'), findsOneWidget);
    expect(find.text('Question 1'), findsNothing);
    expect(find.text('Question 2'), findsOneWidget);
  });

  testWidgets('marking a question moves it to Reviewed, back does not', (
    tester,
  ) async {
    await openFailedQuiz(tester, correct: 2);

    await tester.tap(find.text('Question 3'));
    await tester.pumpAndSettle();
    expect(find.text('Explanation 3'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('2 left'), findsOneWidget);

    await markReviewed(tester, 'Question 3');
    expect(find.text('1 left'), findsOneWidget);
    expect(find.text('Question 3'), findsNothing);
    expect(find.text('Reviewed (1)'), findsOneWidget);

    // It can be opened again, without the button.
    await tester.tap(find.text('Reviewed (1)'));
    await tester.pump();
    await tester.tap(find.text('Question 3'));
    await tester.pumpAndSettle();
    expect(find.text('Explanation 3'), findsOneWidget);
    expect(find.text('Mark as reviewed'), findsNothing);
  });

  testWidgets('Try again is filled only when every mistake is reviewed', (
    tester,
  ) async {
    await openFailedQuiz(tester, correct: 3);
    AppButton button() => tester.widget(find.byType(AppButton));
    expect(button().outlined, isTrue);

    await markReviewed(tester, 'Question 4');

    expect(find.text('All mistakes reviewed'), findsOneWidget);
    expect(button().outlined, isFalse);
  });

  testWidgets('a new attempt starts a new review list', (tester) async {
    await openFailedQuiz(tester, correct: 3);
    await markReviewed(tester, 'Question 4');

    await takeQuiz(tester, 'B');

    expect(find.text('4 left'), findsOneWidget);
    expect(find.text('Reviewed (1)'), findsNothing);
  });

  testWidgets('a 40 question quiz scrolls and keeps Try again on screen', (
    tester,
  ) async {
    await openFailedQuiz(tester, correct: 10, questionCount: 40);

    expect(find.text('10 of 40'), findsOneWidget);
    expect(find.text('Not passed yet. You need 32 to pass.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Question 40'), 300);
    expect(find.text('Try again').hitTestable(), findsOneWidget);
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

    expect(find.text('1 of 4'), findsOneWidget);
    expect(find.text('Question 1'), findsNothing);
    expect(find.text('Question 2'), findsOneWidget);
    expect(find.text('Question 3'), findsOneWidget);
    expect(find.text('Question 4'), findsOneWidget);
    await tester.tap(find.text('Question 3'));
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

    expect(find.text('4 of 4'), findsOneWidget);
    expect(find.text('Passed'), findsOneWidget);
    expect(find.text('No mistakes'), findsOneWidget);
  });

  group('progress', () {
    testWidgets('a pass adds the quiz point and keeps the older records', (
      tester,
    ) async {
      final reports = await openQuizPoint(tester);
      await takeQuiz(tester, 'A');
      expect(reports, hasLength(1));
      expect(reports.single.map((p) => p.pointId), [
        'lesson-point',
        'quiz-point',
      ]);
    });

    testWidgets('a fail reports nothing, a later pass reports once', (
      tester,
    ) async {
      final reports = await openQuizPoint(tester);
      await takeQuiz(tester, 'B');
      expect(reports, isEmpty);
      await takeQuiz(tester, 'A');
      expect(reports, hasLength(1));
    });

    testWidgets('passing again does not report again', (tester) async {
      final reports = await openQuizPoint(tester);
      await takeQuiz(tester, 'A');
      await takeQuiz(tester, 'A');
      expect(reports, hasLength(1));
    });
  });
}
