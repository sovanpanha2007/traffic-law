import 'package:flutter_test/flutter_test.dart';

import 'package:traffic_law/main.dart';

import 'support/fixtures.dart';

void main() {
  testWidgets('MainApp shows the quiz dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(MainApp(quiz: buildQuiz()));

    expect(find.text('Traffic Law Quiz'), findsOneWidget);
    expect(find.text('No results yet'), findsOneWidget);
    expect(find.text('Attempts: 0'), findsOneWidget);
    expect(find.text('Attempt Quiz'), findsOneWidget);
  });
}
