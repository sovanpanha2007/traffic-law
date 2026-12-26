import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/ui/widgets/badge_image.dart';

void main() {
  Future<void> pumpBadge(
    WidgetTester tester,
    String? path, {
    bool earned = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BadgeImage(path: path, size: 56, earned: earned),
      ),
    );
    // Gives the picture real time to load.
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
  }

  testWidgets('an earned badge shows the picture of its quiz', (tester) async {
    await pumpBadge(tester, 'assets/badge/quiz-penalties.png');

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/badge/quiz-penalties.png',
    );
    expect(find.byIcon(Icons.emoji_events), findsNothing);
  });

  testWidgets('a quiz without a picture shows a trophy', (tester) async {
    await pumpBadge(tester, null);

    expect(find.byIcon(Icons.emoji_events), findsOneWidget);
  });

  testWidgets('a wrong path shows a trophy', (tester) async {
    await pumpBadge(tester, 'assets/badge/missing.png');

    expect(find.byIcon(Icons.emoji_events), findsOneWidget);
  });

  testWidgets('a locked badge shows a lock, not the picture', (tester) async {
    await pumpBadge(tester, 'assets/badge/quiz-penalties.png', earned: false);

    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });
}
