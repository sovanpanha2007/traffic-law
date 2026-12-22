import 'package:flutter_test/flutter_test.dart';

import 'package:traffic_law/main.dart';

void main() {
  testWidgets('MainApp shows the quiz dashboard placeholder', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MainApp());

    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('No results yet'), findsOneWidget);
  });
}
