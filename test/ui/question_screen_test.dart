import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/ui/screens/quiz/question/question_screen.dart';

import '../support/fixtures.dart';

// buildQuiz: every question has options A (correct) and B (wrong).
Future<void> openQuestionScreen(
  WidgetTester tester, {
  int questionCount = 2,
  ValueChanged<QuizAttempt>? onFinished,
}) async {
  final quiz = buildQuiz(questionCount: questionCount);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => ElevatedButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => QuestionScreen(
                quiz: quiz,
                onFinished: onFinished ?? (attempt) {},
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the first question without an explanation', (
    tester,
  ) async {
    await openQuestionScreen(tester);

    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('Question 1'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('Explanation 1'), findsNothing);
    expect(find.text('Next'), findsNothing);
  });

  testWidgets('correct answer shows a check, the explanation and Next', (
    tester,
  ) async {
    await openQuestionScreen(tester);

    await tester.tap(find.text('A'));
    await tester.pump();

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsNothing);
    expect(find.text('Explanation 1'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('wrong answer shows a cross and reveals the correct one', (
    tester,
  ) async {
    await openQuestionScreen(tester);

    await tester.tap(find.text('B'));
    await tester.pump();

    expect(find.byIcon(Icons.cancel), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('tapping another option after answering changes nothing', (
    tester,
  ) async {
    await openQuestionScreen(tester);

    await tester.tap(find.text('B'));
    await tester.pump();
    await tester.tap(find.text('A'));
    await tester.pump();

    expect(find.byIcon(Icons.cancel), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('Explanation 1'), findsOneWidget);
  });

  testWidgets('Finish reports the attempt and goes back', (tester) async {
    final finished = <QuizAttempt>[];
    await openQuestionScreen(tester, onFinished: finished.add);

    await tester.tap(find.text('A')); // correct
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Question 2 of 2'), findsOneWidget);

    await tester.tap(find.text('B')); // wrong
    await tester.pump();
    expect(find.text('Next'), findsNothing);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(finished.length, 1);
    expect(finished.first.isSubmitted, true);
    expect(finished.first.correctCount, 1);
    expect(find.text('open'), findsOneWidget);
    expect(find.text('Question 2 of 2'), findsNothing);
  });
}
