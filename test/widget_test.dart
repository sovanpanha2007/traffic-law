import 'package:flutter_test/flutter_test.dart';

import 'package:traffic_law/main.dart';
import 'package:traffic_law/ui/screens/shell/app_shell.dart';

void main() {
  testWidgets('MainApp opens the app shell', (WidgetTester tester) async {
    await tester.pumpWidget(const MainApp());

    expect(find.byType(AppShell), findsOneWidget);
  });
}
