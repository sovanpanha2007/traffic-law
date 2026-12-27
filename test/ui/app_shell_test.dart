import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/ui/screens/shell/app_shell.dart';

import '../support/fixtures.dart';

void main() {
  late int loads;

  Future<void> pumpShell(WidgetTester tester) async {
    loads = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          loadTopics: () async {
            loads++;
            return [
              LearningTopic(
                id: 't1',
                title: 'Topic 1',
                points: [for (var i = 1; i <= 30; i++) lesson('p$i')],
              ),
            ];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  int selectedTab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  Finder inBar(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  // The text of the open tab, not the one in the bottom bar.
  Finder inBody(String text) =>
      find.descendant(of: find.byType(IndexedStack), matching: find.text(text));

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(inBar(label));
    await tester.pumpAndSettle();
  }

  testWidgets('opens on Home with the roadmap', (tester) async {
    await pumpShell(tester);

    expect(selectedTab(tester), 0);
    expect(inBody('Topic 1'), findsOneWidget);
    expect(inBody('Badges'), findsNothing);
  });

  testWidgets('tapping a tab selects it and shows its name', (tester) async {
    await pumpShell(tester);

    await openTab(tester, 'Badges');
    expect(selectedTab(tester), 1);
    expect(inBody('Badges'), findsOneWidget);
    expect(inBody('Topic 1'), findsNothing);

    await openTab(tester, 'Dashboard');
    expect(selectedTab(tester), 2);
    expect(inBody('Dashboard'), findsOneWidget);
    expect(inBody('Badges'), findsNothing);
  });

  testWidgets('the roadmap stays scrolled and loads once', (tester) async {
    await pumpShell(tester);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    double offset() =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;
    final before = offset();
    expect(before, greaterThan(0));

    await openTab(tester, 'Badges');
    await openTab(tester, 'Home');

    expect(offset(), before);
    expect(loads, 1);
  });
}
