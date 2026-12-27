import 'package:flutter_test/flutter_test.dart';

import 'package:traffic_law/main.dart';
import 'package:traffic_law/model/achievement/certificate.dart';
import 'package:traffic_law/ui/screens/shell/app_shell.dart';

import 'support/fake_attempt_store.dart';
import 'support/fake_certificate_store.dart';
import 'support/fake_progress_store.dart';
import 'support/fixtures.dart';

void main() {
  testWidgets(
    'MainApp opens the app shell with the saved progress and certificate',
    (WidgetTester tester) async {
      final progress = [done('p1')];
      final certificate = Certificate(holderName: 'Sok', issuedAt: submittedAt);
      final attempts = {
        'quiz_1': [answerAll(buildQuiz(), correct: 4)],
      };
      await tester.pumpWidget(
        MainApp(
          store: FakeProgressStore(),
          progress: progress,
          attemptStore: FakeAttemptStore(),
          attempts: attempts,
          certificateStore: FakeCertificateStore(),
          certificate: certificate,
        ),
      );

      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(shell.progress, progress);
      expect(shell.attempts, attempts);
      expect(shell.certificate, certificate);
    },
  );
}
