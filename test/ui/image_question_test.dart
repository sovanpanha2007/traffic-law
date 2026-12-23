import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/quiz/question.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/ui/screens/quiz/question/question_screen.dart';
import 'package:traffic_law/ui/screens/quiz/review/review_screen.dart';
import 'package:traffic_law/ui/widgets/answer_option_tile.dart';
import 'package:traffic_law/ui/widgets/asset_image_box.dart';
import 'package:traffic_law/ui/widgets/image_answer_tile.dart';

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
      home: QuestionScreen(
        quiz: quiz,
        onFinished: (attempt) {},
        onReceiveBadge: () {},
      ),
    ),
  );
  // Let the missing image fail to load so the fallback icon appears.
  await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
  await tester.pump();
}

void main() {
  testWidgets('image question with text options shows one image and a list', (
    tester,
  ) async {
    await openQuestion(tester, questionWithImage);

    expect(find.byType(AssetImageBox), findsOneWidget);
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    expect(find.byType(AnswerOptionTile), findsNWidgets(2));
    expect(find.byType(GridView), findsNothing);
    expect(find.text('What does this sign mean?'), findsOneWidget);
  });

  testWidgets('image options show a grid, correct tap shows check', (
    tester,
  ) async {
    await openQuestion(tester, questionWithImageOptions);

    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(ImageAnswerTile), findsNWidgets(4));
    expect(find.byIcon(Icons.image_not_supported_outlined), findsNWidgets(4));

    await tester.tap(find.byType(ImageAnswerTile).first);
    await tester.pump();

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsNothing);
    expect(find.text('The first sign is stop.'), findsOneWidget);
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

  testWidgets('review shows image options in a grid with the answer marks', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ReviewScreen(
          question: questionWithImageOptions,
          selectedOptionId: 'b',
        ),
      ),
    );

    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(ImageAnswerTile), findsNWidgets(4));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsOneWidget);
  });

  testWidgets('review shows the question image above the text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ReviewScreen(question: questionWithImage, selectedOptionId: 'a'),
      ),
    );

    expect(find.byType(AssetImageBox), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
  });
}
