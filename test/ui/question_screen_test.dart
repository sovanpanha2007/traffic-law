import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/quiz/question.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/ui/screens/quiz/question/question_screen.dart';
import 'package:traffic_law/ui/theme/theme.dart';
import 'package:traffic_law/ui/widgets/answer_option_tile.dart';

import '../support/fixtures.dart';

// Long enough to wrap onto several lines.
const longOption =
    'Slow down, give way to every vehicle already on the road, and continue '
    'only when it is safe to do so without forcing another driver to brake';

const threeOptionQuiz = Quiz(
  id: 'quiz_1',
  questions: [
    Question(
      id: 'q1',
      text: 'What must a driver do?',
      options: [
        AnswerOption(id: 'a', text: 'A'),
        AnswerOption(id: 'b', text: 'B'),
        AnswerOption(id: 'c', text: longOption),
      ],
      correctOptionId: 'a',
      explanation: 'Explanation 1',
    ),
  ],
);

// buildQuiz: every question has options A (correct) and B (wrong).
Future<void> openQuestionScreen(
  WidgetTester tester, {
  int questionCount = 2,
  ValueChanged<QuizAttempt>? onFinished,
  Quiz? quiz,
}) async {
  final shownQuiz = quiz ?? buildQuiz(questionCount: questionCount);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => ElevatedButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => QuestionScreen(
                quiz: shownQuiz,
                onFinished: onFinished ?? (attempt) {},
                onReceiveBadge: () {},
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

  testWidgets('after a wrong tap tiles stay white, only borders and icons', (
    tester,
  ) async {
    await openQuestionScreen(tester, quiz: threeOptionQuiz);

    await tester.tap(find.text('B'));
    await tester.pump();

    final tiles = find.byType(AnswerOptionTile);
    const borderColors = [AppTheme.correct, AppTheme.wrong, AppTheme.textSub];
    const icons = [Icons.check_circle, Icons.cancel, null];
    for (var i = 0; i < 3; i++) {
      final tile = tiles.at(i);
      final container = tester.widget<Container>(
        find.descendant(of: tile, matching: find.byType(Container)),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, AppTheme.background);
      expect(decoration.border, Border.all(color: borderColors[i]));
      expect(decoration.borderRadius, BorderRadius.circular(12));
      final inkWell = tester.widget<InkWell>(
        find.descendant(of: tile, matching: find.byType(InkWell)),
      );
      expect(inkWell.borderRadius, BorderRadius.circular(12));

      final icon = icons[i];
      final shownIcons = find.descendant(of: tile, matching: find.byType(Icon));
      if (icon == null) {
        expect(shownIcons, findsNothing);
      } else {
        expect(tester.widget<Icon>(shownIcons).icon, icon);
      }
    }
  });

  testWidgets('tiles have no numbers', (tester) async {
    await openQuestionScreen(tester, quiz: threeOptionQuiz);

    for (final number in ['1', '2', '3', '4']) {
      expect(find.text(number), findsNothing);
    }
  });

  testWidgets('answering does not move or rewrap the tiles', (tester) async {
    await openQuestionScreen(tester, quiz: threeOptionQuiz);
    final tiles = find.byType(AnswerOptionTile);
    List<Rect> rects() => [
      for (var i = 0; i < 3; i++) tester.getRect(tiles.at(i)),
      for (final text in ['A', 'B', longOption])
        tester.getRect(find.text(text)),
    ];
    // The long option really wraps.
    expect(
      tester.getSize(find.text(longOption)).height,
      greaterThan(tester.getSize(find.text('A')).height),
    );
    final before = rects();

    await tester.tap(find.text('B'));
    await tester.pump();

    expect(rects(), before);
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

  testWidgets('Finish reports the attempt and shows the fail screen', (
    tester,
  ) async {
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
    expect(find.text('Failed'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Question 2 of 2'), findsNothing);
  });

  testWidgets('timer starts at 10:00 and counts down each second', (
    tester,
  ) async {
    await openQuestionScreen(tester);
    expect(find.text('10:00'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));

    expect(find.text('09:59'), findsOneWidget);
  });

  testWidgets('time running out submits the attempt with no answers', (
    tester,
  ) async {
    final finished = <QuizAttempt>[];
    await openQuestionScreen(tester, onFinished: finished.add);

    // A single pump fires the periodic timer once per elapsed second.
    await tester.pump(Quiz.topicTimeLimit);
    await tester.pumpAndSettle();

    expect(finished.length, 1);
    expect(finished.first.isSubmitted, true);
    expect(finished.first.correctCount, 0);
    expect(find.text('Failed'), findsOneWidget);
    expect(find.text('Question 1 of 2'), findsNothing);
  });

  testWidgets('time running out keeps the answers already given', (
    tester,
  ) async {
    final finished = <QuizAttempt>[];
    await openQuestionScreen(tester, onFinished: finished.add);

    await tester.tap(find.text('A'));
    await tester.pump();
    await tester.pump(Quiz.topicTimeLimit);
    await tester.pumpAndSettle();

    expect(finished.length, 1);
    expect(finished.first.correctCount, 1);
    expect(find.text('Failed'), findsOneWidget);
  });

  testWidgets('back asks to quit, Cancel stays, Quit leaves without saving', (
    tester,
  ) async {
    final finished = <QuizAttempt>[];
    await openQuestionScreen(tester, onFinished: finished.add);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Quit quiz?'), findsOneWidget);
    expect(find.text('Your answers will not be saved.'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Quit quiz?'), findsNothing);
    expect(find.text('Question 1 of 2'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quit'));
    await tester.pumpAndSettle();

    expect(find.text('open'), findsOneWidget);
    expect(find.text('Question 1 of 2'), findsNothing);
    expect(finished, isEmpty);
  });

  testWidgets(
    'time running out while the quit dialog is open leaves the screen',
    (tester) async {
      final finished = <QuizAttempt>[];
      await openQuestionScreen(tester, onFinished: finished.add);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Quit quiz?'), findsOneWidget);

      await tester.pump(Quiz.topicTimeLimit);
      await tester.pumpAndSettle();

      expect(finished.length, 1);
      expect(finished.first.isSubmitted, true);
      expect(find.text('Quit quiz?'), findsNothing);
      expect(find.text('Question 1 of 2'), findsNothing);
      expect(find.text('Failed'), findsOneWidget);
    },
  );

  testWidgets('Finish with every answer correct shows the pass screen', (
    tester,
  ) async {
    await openQuestionScreen(tester);

    await tester.tap(find.text('A'));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.tap(find.text('A'));
    await tester.pump();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(find.text('Traffic Law Badge'), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Question 2 of 2'), findsNothing);
  });
}
