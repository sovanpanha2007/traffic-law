import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/main.dart';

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
}
