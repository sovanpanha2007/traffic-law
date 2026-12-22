import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/ui/screens/quiz/result/fail_screen.dart';
import 'package:traffic_law/ui/screens/quiz/result/pass_screen.dart';

void main() {
  testWidgets(
    'PassScreen shows the badge and score, Receive badge calls back',
    (tester) async {
      var received = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PassScreen(
                    correct: 8,
                    total: 10,
                    onReceiveBadge: () => received++,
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

      await tester.tap(find.text('Receive badge'));
      await tester.pumpAndSettle();

      expect(received, 1);
      expect(find.text('home'), findsOneWidget);
      expect(find.text('Traffic Law Badge'), findsNothing);
    },
  );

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

  testWidgets('Review content shows a Coming soon message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: FailScreen(correct: 3, total: 10)),
    );

    await tester.tap(find.text('Review content'));
    await tester.pump();

    expect(find.text('Coming soon'), findsOneWidget);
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
