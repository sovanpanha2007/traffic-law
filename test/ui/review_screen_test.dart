import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/ui/screens/quiz/review/review_screen.dart';

import '../support/fixtures.dart';

Future<void> pumpReview(WidgetTester tester, String? selected) {
  final question = buildQuiz(questionCount: 1).questions.first;
  return tester.pumpWidget(
    MaterialApp(
      home: ReviewScreen(
        question: question,
        selectedOptionId: selected,
        onMarkReviewed: null,
      ),
    ),
  );
}

void main() {
  testWidgets('wrong selection shows cross, check and explanation', (
    tester,
  ) async {
    await pumpReview(tester, 'b');

    expect(find.text('Review'), findsOneWidget);
    expect(find.text('Question 1'), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('Explanation 1'), findsOneWidget);
    expect(find.text('Mark as reviewed'), findsNothing);
    expect(find.text('Not answered'), findsNothing);
  });

  testWidgets('correct selection shows only the check', (tester) async {
    await pumpReview(tester, 'a');

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsNothing);
  });

  testWidgets('no selection shows Not answered and the correct option', (
    tester,
  ) async {
    await pumpReview(tester, null);

    expect(find.text('Not answered'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsNothing);
  });
}
