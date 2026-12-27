import 'package:flutter_test/flutter_test.dart';

import 'package:traffic_law/main.dart';
import 'package:traffic_law/ui/screens/shell/app_shell.dart';

import 'support/fake_progress_store.dart';
import 'support/fixtures.dart';

void main() {
  testWidgets('MainApp opens the app shell with the saved progress', (
    WidgetTester tester,
  ) async {
    final progress = [done('p1')];
    await tester.pumpWidget(
      MainApp(store: FakeProgressStore(), progress: progress),
    );

    final shell = tester.widget<AppShell>(find.byType(AppShell));
    expect(shell.progress, progress);
  });
}
