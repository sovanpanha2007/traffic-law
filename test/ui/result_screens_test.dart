import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/ui/screens/quiz/result/fail_screen.dart';
import 'package:traffic_law/ui/screens/quiz/result/pass_screen.dart';

void main() {
  testWidgets('PassScreen shows the badge and score, Continue goes back', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PassScreen(
                  imagePath: 'assets/badge/quiz-law-batch1.png',
                  correct: 8,
                  total: 10,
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

    expect(find.text('Traffic Law Badge'), findsOneWidget);
    expect(find.text('You passed!'), findsOneWidget);
    expect(find.text('8 / 10'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(find.text('Traffic Law Badge'), findsNothing);
  });

  testWidgets('FailScreen shows the failed status with an icon and the score', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: FailScreen(correct: 3, total: 10)),
    );

    expect(find.text('Failed'), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsOneWidget);
    expect(find.text('3 / 10'), findsOneWidget);
  });

  testWidgets('View board and Review content have the same shape and size', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FailScreen(correct: 3, total: 10, onReviewLesson: () {}),
      ),
    );

    final viewBoard = find.widgetWithText(ElevatedButton, 'View board');
    final review = find.widgetWithText(OutlinedButton, 'Review content');
    final viewShape = tester.widget<ElevatedButton>(viewBoard).style!.shape!;
    final reviewShape = tester.widget<OutlinedButton>(review).style!.shape!;

    expect(
      viewShape.resolve({}),
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
    );
    expect(
      reviewShape.resolve({}),
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
    );
    expect(tester.getSize(viewBoard), tester.getSize(review));
  });

  testWidgets('no Review content button without a lesson', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: FailScreen(correct: 3, total: 10)),
    );

    expect(find.text('View board'), findsOneWidget);
    expect(find.text('Review content'), findsNothing);
  });

  testWidgets('View board goes back to the previous screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const FailScreen(correct: 3, total: 10),
              ),
            ),
            child: const Text('home'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
    expect(find.text('Failed'), findsOneWidget);

    await tester.tap(find.text('View board'));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(find.text('Failed'), findsNothing);
  });
}
