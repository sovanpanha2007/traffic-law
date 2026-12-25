import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/quiz/question.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/service/user_progress_service.dart';
import 'package:traffic_law/ui/screens/quiz/dashboard/quiz_dashboard_screen.dart';
import 'package:traffic_law/ui/screens/quiz/question/question_screen.dart';
import 'package:traffic_law/ui/screens/quiz/review/review_screen.dart';
import 'package:traffic_law/ui/theme/theme.dart';
import 'package:traffic_law/ui/widgets/answer_option_tile.dart';
import 'package:traffic_law/ui/widgets/asset_image_box.dart';
import 'package:traffic_law/ui/widgets/explanation_box.dart';
import 'package:traffic_law/ui/widgets/image_answer_tile.dart';

import '../support/fixtures.dart';

// The image files do not exist: the fallback icon is shown instead.
const questionWithImage = Question(
  id: 'q1',
  text: 'What does this sign mean?',
  imagePath: 'assets/images/test_sign.png',
  options: [
    AnswerOption(id: 'a', text: 'Stop'),
    AnswerOption(id: 'b', text: 'Yield'),
  ],
  correctOptionId: 'a',
  explanation: 'It is a stop sign.',
);

const questionWithImageOptions = Question(
  id: 'q1',
  text: 'Which sign means stop?',
  options: [
    AnswerOption(id: 'a', text: 'Stop', imagePath: 'assets/images/a.png'),
    AnswerOption(id: 'b', text: 'Yield', imagePath: 'assets/images/b.png'),
    AnswerOption(id: 'c', text: 'Park', imagePath: 'assets/images/c.png'),
    AnswerOption(id: 'd', text: 'Turn', imagePath: 'assets/images/d.png'),
  ],
  correctOptionId: 'a',
  explanation: 'The first sign is stop.',
);

Future<void> openQuestion(WidgetTester tester, Question question) async {
  final quiz = Quiz(id: 'quiz_1', questions: [question]);
  await tester.pumpWidget(
    MaterialApp(
      home: QuestionScreen(quiz: quiz, onFinished: (attempt) {}),
    ),
  );
  // Let the missing image fail to load so the fallback icon appears.
  await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
  await tester.pump();
}

// 4 pictures of the same size: 2 next to each other, then 2 below.
void expectTwoInARow(WidgetTester tester) {
  final tiles = find.byType(ImageAnswerTile);
  expect(tiles, findsNWidgets(4));
  final first = tester.getRect(tiles.at(0));
  final second = tester.getRect(tiles.at(1));
  final third = tester.getRect(tiles.at(2));
  expect(second.top, first.top);
  expect(second.left, first.right + 12);
  expect(second.size, first.size);
  expect(third.left, first.left);
  expect(third.top, first.bottom + 12);
}

void main() {
  testWidgets('image question with text options shows one image and a list', (
    tester,
  ) async {
    await openQuestion(tester, questionWithImage);

    expect(find.byType(AssetImageBox), findsOneWidget);
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    expect(find.byType(AnswerOptionTile), findsNWidgets(2));
    expect(find.byType(ImageAnswerTile), findsNothing);
    expect(find.text('What does this sign mean?'), findsOneWidget);
  });

  testWidgets('image options show a grid, correct tap shows check', (
    tester,
  ) async {
    await openQuestion(tester, questionWithImageOptions);

    expectTwoInARow(tester);
    expect(find.byIcon(Icons.image_not_supported_outlined), findsNWidgets(4));

    await tester.tap(find.byType(ImageAnswerTile).first);
    await tester.pump();

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsNothing);
    expect(find.text('The first sign is stop.'), findsOneWidget);
    final gap =
        tester.getTopLeft(find.byType(ExplanationBox)).dy -
        tester.getBottomLeft(find.byType(ImageAnswerTile).last).dy;
    expect(gap, 12);
  });

  testWidgets('wrong image tap shows cross and check, second tap is ignored', (
    tester,
  ) async {
    await openQuestion(tester, questionWithImageOptions);

    await tester.tap(find.byType(ImageAnswerTile).at(1));
    await tester.pump();

    expect(find.byIcon(Icons.cancel), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await tester.tap(find.byType(ImageAnswerTile).at(2));
    await tester.pump();

    expect(find.byIcon(Icons.cancel), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('after a wrong tap image tiles stay white with no numbers', (
    tester,
  ) async {
    await openQuestion(tester, questionWithImageOptions);
    final tiles = find.byType(ImageAnswerTile);

    await tester.tap(tiles.at(1));
    await tester.pump();

    const borderColors = [
      AppTheme.correct,
      AppTheme.wrong,
      AppTheme.textSub,
      AppTheme.textSub,
    ];
    const icons = [Icons.check_circle, Icons.cancel, null, null];
    for (var i = 0; i < 4; i++) {
      final tile = tiles.at(i);
      final container = tester.widget<Container>(
        find.descendant(of: tile, matching: find.byType(Container)),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, AppTheme.background);
      expect(decoration.border, Border.all(color: borderColors[i]));
      expect(decoration.borderRadius, BorderRadius.circular(12));

      // The missing image shows its own fallback icon, so look for the mark.
      for (final mark in [Icons.check_circle, Icons.cancel]) {
        expect(
          find.descendant(of: tile, matching: find.byIcon(mark)),
          mark == icons[i] ? findsOneWidget : findsNothing,
        );
      }
    }
    for (final number in ['1', '2', '3', '4']) {
      expect(find.text(number), findsNothing);
    }
  });

  testWidgets('answering does not move the picture, the mark is top right', (
    tester,
  ) async {
    await openQuestion(tester, questionWithImageOptions);
    final tiles = find.byType(ImageAnswerTile);
    final pictures = find.byType(AssetImageBox);
    List<Rect> rects() => [
      for (var i = 0; i < 4; i++) tester.getRect(tiles.at(i)),
      for (var i = 0; i < 4; i++) tester.getRect(pictures.at(i)),
    ];
    final before = rects();

    await tester.tap(tiles.at(1));
    await tester.pump();

    expect(rects(), before);
    final tile = tester.getRect(tiles.first);
    expect(tester.getCenter(pictures.first), tile.center);
    final mark = tester.getRect(find.byIcon(Icons.check_circle));
    expect(mark.top, tile.top + 5); // 4 from the edge, inside the 1px border
    expect(mark.right, tile.right - 5);
  });

  testWidgets('review shows image options in a grid with the answer marks', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ReviewScreen(
          question: questionWithImageOptions,
          selectedOptionId: 'b',
          onMarkReviewed: null,
        ),
      ),
    );

    expectTwoInARow(tester);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsOneWidget);
  });

  testWidgets('review shows the question image above the text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ReviewScreen(
          question: questionWithImage,
          selectedOptionId: 'a',
          onMarkReviewed: null,
        ),
      ),
    );

    expect(find.byType(AssetImageBox), findsOneWidget);
    expect(find.byType(ImageAnswerTile), findsNothing);
  });

  testWidgets('screen readers hear picture numbers, not the answer', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openQuestion(tester, questionWithImageOptions);

    for (var i = 1; i <= 4; i++) {
      expect(find.bySemanticsLabel(RegExp('Picture $i')), findsOneWidget);
    }
    expect(find.bySemanticsLabel(RegExp('Yield')), findsNothing);
    handle.dispose();
  });

  for (final question in [questionWithImage, questionWithImageOptions]) {
    testWidgets('"${question.text}" can be reviewed from the dashboard', (
      tester,
    ) async {
      var quiz = Quiz(id: 'quiz_1', questions: [question]);
      quiz = UserProgressService().recordAttempt(
        quiz,
        answerAll(quiz, correct: 0),
      );
      await tester.pumpWidget(
        MaterialApp(home: QuizDashboardScreen(quiz: quiz)),
      );

      await tester.tap(find.text(question.text));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.cancel), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      await tester.tap(find.text('Mark as reviewed'));
      await tester.pumpAndSettle();

      expect(find.text('All mistakes reviewed'), findsOneWidget);
    });
  }
}
