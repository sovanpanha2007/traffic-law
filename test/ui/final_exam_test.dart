import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/achievement/certificate.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/model/quiz/question.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/ui/screens/final_exam/exam_question_screen.dart';
import 'package:traffic_law/ui/screens/final_exam/exam_result_screen.dart';
import 'package:traffic_law/ui/screens/final_exam/final_exam_screen.dart';
import 'package:traffic_law/ui/screens/quiz/review/review_screen.dart';
import 'package:traffic_law/ui/widgets/answer_option_tile.dart';
import 'package:traffic_law/ui/widgets/image_answer_tile.dart';
import 'package:traffic_law/ui/widgets/review_tile.dart';

import '../support/fixtures.dart';

// Every question has options A (correct) and B (wrong).
Quiz examOf(int questionCount) => Quiz(
  id: 'final-exam',
  type: QuizType.finalExam,
  questions: buildQuiz(questionCount: questionCount).questions,
);

void main() {
  group('exam page', () {
    final topics = [
      LearningTopic(
        id: 't1',
        title: 'Topic 1',
        points: [QuizPoint(id: 'p1', title: 'Quiz p1', quiz: buildQuiz())],
      ),
    ];

    late bool broken;
    Certificate? saved;

    setUp(() {
      broken = false;
      saved = null;
    });

    Future<void> pumpPage(WidgetTester tester, [Certificate? certificate]) =>
        tester.pumpWidget(
          MaterialApp(
            home: FinalExamScreen(
              topics: topics,
              certificate: certificate,
              onCertificate: (earned) async {
                if (broken) throw StateError('cannot write');
                saved = earned;
              },
            ),
          ),
        );

    Future<void> typeName(WidgetTester tester, String name) async {
      await tester.enterText(find.byType(TextField), name);
      await tester.pumpAndSettle();
    }

    testWidgets('shows the rules', (tester) async {
      await pumpPage(tester);

      expect(find.text('4 questions'), findsOneWidget);
      expect(
        find.text('You have 60 minutes. Get 4 right to pass.'),
        findsOneWidget,
      );
    });

    testWidgets('Start exam tapped twice opens one exam', (tester) async {
      await pumpPage(tester);
      await typeName(tester, 'Sok');
      await tester.tap(find.text('Start exam'));
      await tester.tap(find.text('Start exam'));
      await tester.pumpAndSettle();

      expect(
        find.byType(ExamQuestionScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.text('Question 1 of 4'), findsOneWidget);
    });

    // Every question has options A (correct) and B (wrong).
    Future<void> takeExam(WidgetTester tester, String option) async {
      await tester.tap(find.text('Start exam'));
      await tester.pumpAndSettle();
      for (var i = 1; i <= 4; i++) {
        await tester.tap(find.text(option));
        await tester.pump();
        await tester.tap(find.text(i == 4 ? 'Submit' : 'Next'));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Submit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
    }

    testWidgets('after a fail the name stays and the exam can start again', (
      tester,
    ) async {
      await pumpPage(tester);
      await typeName(tester, 'Sok');
      await takeExam(tester, 'B');
      expect(saved, isNull);
      expect(find.text('Sok'), findsOneWidget);

      await tester.tap(find.text('Start exam'));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 4'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Next'), findsOneWidget);
    });

    testWidgets('the exam does not start without a name', (tester) async {
      await pumpPage(tester);
      for (final name in ['', '  ', 'សុខ', '123']) {
        await typeName(tester, name);
        await tester.tap(find.text('Start exam'));
        await tester.pumpAndSettle();
        expect(find.text('Type your name first.'), findsOneWidget);
        expect(find.byType(ExamQuestionScreen), findsNothing);
      }

      await typeName(tester, 'Sok');
      expect(find.text('Type your name first.'), findsNothing);
    });

    testWidgets('only allowed characters can be typed, up to 40', (
      tester,
    ) async {
      await pumpPage(tester);
      final field = tester.widget<TextField>(find.byType(TextField));

      await typeName(tester, "Anne-Marie O'Neil 2 សុខ Jr.");
      expect(field.controller?.text, "Anne-Marie O'Neil   Jr.");
      await typeName(tester, 'a' * 50);
      expect(field.controller?.text, 'a' * 40);
    });

    testWidgets('a pass shows the certificate with name and date', (
      tester,
    ) async {
      await pumpPage(tester);
      await typeName(tester, ' Sok Dara ');
      await takeExam(tester, 'A');

      final date = saved!.issuedAt;
      expect(find.text('Sok Dara'), findsOneWidget);
      expect(
        find.text('${date.day}/${date.month}/${date.year}'),
        findsOneWidget,
      );
      expect(find.text('Start exam'), findsNothing);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('a failed save keeps the certificate, Try again saves it', (
      tester,
    ) async {
      broken = true;
      await pumpPage(tester);
      await typeName(tester, 'Sok');
      await takeExam(tester, 'A');
      expect(find.text('Sok'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsOneWidget);

      broken = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(saved?.holderName, 'Sok');
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Sok'), findsOneWidget);
    });

    testWidgets('an earned certificate is shown, without an exam', (
      tester,
    ) async {
      await pumpPage(
        tester,
        Certificate(holderName: 'Sok', issuedAt: submittedAt),
      );

      expect(find.text('Sok'), findsOneWidget);
      expect(find.text('8/12/2026'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Start exam'), findsNothing);
    });

    testWidgets('fits a small phone with large text and the keyboard', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpPage(tester);
      await tester.scrollUntilVisible(
        find.byType(TextField),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await typeName(tester, 'Sok');
      expect(tester.takeException(), isNull);
    });
  });

  group('exam result', () {
    Future<void> pumpResult(WidgetTester tester, {required int correct}) {
      final exam = examOf(5);
      return tester.pumpWidget(
        MaterialApp(
          home: ExamResultScreen(
            exam: exam,
            attempt: answerAll(exam, correct: correct),
          ),
        ),
      );
    }

    List<String> mistakes(WidgetTester tester) => [
      for (final tile in tester.widgetList<ReviewTile>(find.byType(ReviewTile)))
        tile.text,
    ];

    testWidgets('a failed exam lists the wrong questions', (tester) async {
      await pumpResult(tester, correct: 3);

      expect(find.text('Failed'), findsOneWidget);
      expect(find.text('Your mistakes (2)'), findsOneWidget);
      expect(mistakes(tester), ['Question 4', 'Question 5']);
    });

    testWidgets('a passed exam lists them too', (tester) async {
      await pumpResult(tester, correct: 4);

      expect(find.text('Passed'), findsOneWidget);
      expect(mistakes(tester), ['Question 5']);
    });

    testWidgets('everything right: no mistakes', (tester) async {
      await pumpResult(tester, correct: 5);

      expect(find.text('No mistakes'), findsOneWidget);
      expect(mistakes(tester), isEmpty);
    });

    testWidgets('a mistake shows the right answer and the explanation', (
      tester,
    ) async {
      await pumpResult(tester, correct: 4);
      await tester.ensureVisible(find.text('Question 5'));
      await tester.tap(find.text('Question 5'));
      await tester.tap(find.text('Question 5')); // opens only one
      await tester.pumpAndSettle();

      expect(find.byType(ReviewScreen, skipOffstage: false), findsOneWidget);
      AnswerState stateOf(String text) => tester
          .widget<AnswerOptionTile>(find.widgetWithText(AnswerOptionTile, text))
          .state;
      expect(stateOf('A'), AnswerState.correct);
      expect(stateOf('B'), AnswerState.wrong);
      expect(find.text('Explanation 5'), findsOneWidget);
      expect(find.text('Mark as reviewed'), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(mistakes(tester), ['Question 5']);
    });
  });

  group('exam questions', () {
    late DateTime clock;

    setUp(() => clock = startedAt);

    Future<void> openExam(WidgetTester tester, {Quiz? exam}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ExamQuestionScreen(
                    exam: exam ?? examOf(2),
                    onFinished: (_) {},
                    now: () => clock,
                  ),
                ),
              ),
              child: const Text('home'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('home'));
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    Future<void> confirm(WidgetTester tester, String text) async {
      await tester.tap(find.widgetWithText(TextButton, text));
      await tester.pumpAndSettle();
    }

    Future<void> passTime(WidgetTester tester, Duration time) async {
      clock = clock.add(time);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    AnswerState stateOf(WidgetTester tester, String text) => tester
        .widget<AnswerOptionTile>(find.widgetWithText(AnswerOptionTile, text))
        .state;

    testWidgets('an answer is only marked as selected', (tester) async {
      await openExam(tester);
      for (final option in ['B', 'A']) {
        await tap(tester, option);
        expect(stateOf(tester, option), AnswerState.selected);
        expect(stateOf(tester, option == 'A' ? 'B' : 'A'), AnswerState.normal);
        expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
        expect(find.byIcon(Icons.check_circle), findsNothing);
        expect(find.byIcon(Icons.cancel), findsNothing);
        expect(find.text('Explanation 1'), findsNothing);
      }
    });

    testWidgets('Next without an answer says so and stays', (tester) async {
      await openExam(tester);
      final place = tester.getRect(find.widgetWithText(OutlinedButton, 'Next'));
      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(find.text('Pick an answer first.'), findsOneWidget);
      expect(find.text('Question 1 of 2'), findsOneWidget);

      await tap(tester, 'A');
      expect(find.text('Pick an answer first.'), findsNothing);
      final solid = find.widgetWithText(ElevatedButton, 'Next');
      expect(tester.getRect(solid), place);
    });

    testWidgets('Back is always shown, grey on the first question', (
      tester,
    ) async {
      await openExam(tester);
      final back = find.widgetWithText(OutlinedButton, 'Back');
      expect(tester.widget<OutlinedButton>(back).enabled, isFalse);

      await tap(tester, 'A');
      await tap(tester, 'Next');
      expect(tester.widget<OutlinedButton>(back).enabled, isTrue);
    });

    testWidgets('a picture answer is marked as selected', (tester) async {
      const picture = 'assets/images/signs/r3-01.png';
      await openExam(
        tester,
        exam: const Quiz(
          id: 'final-exam',
          type: QuizType.finalExam,
          questions: [
            Question(
              id: 'q1',
              text: 'Which sign?',
              options: [
                AnswerOption(id: 'a', text: 'A', imagePath: picture),
                AnswerOption(id: 'b', text: 'B', imagePath: picture),
              ],
              correctOptionId: 'a',
              explanation: 'Explanation 1',
            ),
          ],
        ),
      );
      await tester.tap(find.byType(ImageAnswerTile).last);
      await tester.pumpAndSettle();

      final tiles = tester.widgetList<ImageAnswerTile>(
        find.byType(ImageAnswerTile),
      );
      expect(tiles.map((t) => t.state), [
        AnswerState.normal,
        AnswerState.selected,
      ]);
      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    });

    testWidgets('Back keeps the answer, and a changed answer counts', (
      tester,
    ) async {
      await openExam(tester);
      await tap(tester, 'B');
      await tap(tester, 'Next');
      expect(stateOf(tester, 'B'), AnswerState.normal);
      await tap(tester, 'A');

      await tap(tester, 'Back');
      expect(find.text('Question 1 of 2'), findsOneWidget);
      expect(stateOf(tester, 'B'), AnswerState.selected);

      await tap(tester, 'A');
      await tap(tester, 'Next');
      await tap(tester, 'Submit');
      await confirm(tester, 'Submit');
      expect(find.text('Passed'), findsOneWidget);
      expect(find.text('You passed the final exam.'), findsOneWidget);
      expect(find.text('2 / 2'), findsOneWidget);
    });

    testWidgets('Submit asks first, Cancel keeps the exam open', (
      tester,
    ) async {
      await openExam(tester, exam: examOf(1));
      await tap(tester, 'B');
      await tap(tester, 'Submit');
      expect(find.text('Submit exam?'), findsOneWidget);

      await confirm(tester, 'Cancel');
      expect(find.text('Question 1 of 1'), findsOneWidget);

      await tap(tester, 'Submit');
      await confirm(tester, 'Submit');
      expect(find.text('Failed'), findsOneWidget);
      expect(find.text('You need 1 right to pass.'), findsOneWidget);
    });

    testWidgets('the timer follows the clock, also after the background', (
      tester,
    ) async {
      await openExam(tester);
      expect(find.text('60:00'), findsOneWidget);

      await passTime(tester, const Duration(minutes: 20));
      expect(find.text('40:00'), findsOneWidget);
    });

    testWidgets('time up submits, questions without an answer are wrong', (
      tester,
    ) async {
      await openExam(tester);
      await tap(tester, 'A');
      await passTime(tester, const Duration(hours: 1));

      expect(find.text('Failed'), findsOneWidget);
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('Your mistakes (1)'), findsOneWidget);

      await tester.ensureVisible(find.text('Question 2'));
      await tap(tester, 'Question 2');
      expect(find.text('Not answered'), findsOneWidget);
    });

    testWidgets('an answer after the time is up does not count', (
      tester,
    ) async {
      await openExam(tester);
      clock = clock.add(const Duration(hours: 2));
      await tap(tester, 'A');

      expect(find.text('0 / 2'), findsOneWidget);
    });

    for (final dialog in ['Submit', 'Quit']) {
      testWidgets('time up while the $dialog dialog is open', (tester) async {
        await openExam(tester, exam: examOf(1));
        await tap(tester, 'A');
        if (dialog == 'Submit') {
          await tap(tester, 'Submit');
        } else {
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
        }
        expect(find.byType(AlertDialog), findsOneWidget);
        await passTime(tester, const Duration(hours: 1));

        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text('Passed'), findsOneWidget);
        await tap(tester, 'Continue');
        expect(find.text('home'), findsOneWidget);
      });
    }

    testWidgets('Quit asks first, then leaves without a result', (
      tester,
    ) async {
      await openExam(tester);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await confirm(tester, 'Cancel');
      expect(find.text('Question 1 of 2'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Quit'));
      // The time runs out while the screen is closing.
      clock = clock.add(const Duration(hours: 1));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.text('home'), findsOneWidget);
      expect(find.byType(ExamResultScreen), findsNothing);
    });
  });
}
