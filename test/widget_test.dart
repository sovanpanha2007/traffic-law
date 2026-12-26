import 'package:flutter_test/flutter_test.dart';

import 'package:traffic_law/main.dart';
import 'package:traffic_law/ui/screens/roadmap/roadmap_screen.dart';

void main() {
  testWidgets('MainApp opens the roadmap', (WidgetTester tester) async {
    await tester.pumpWidget(const MainApp());

    expect(find.byType(RoadmapScreen), findsOneWidget);
  });
}
