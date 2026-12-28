import 'package:flutter/material.dart';

import 'data/attempt_store.dart';
import 'data/certificate_store.dart';
import 'data/lesson_repository.dart';
import 'data/progress_store.dart';
import 'model/achievement/certificate.dart';
import 'model/learning/learning_progress.dart';
import 'model/quiz/quiz_attempt.dart';
import 'ui/screens/shell/app_shell.dart';

Future<void> main() async {
  // binding (dart and flutter's engine since main() load saved data first)
  WidgetsFlutterBinding.ensureInitialized();
  final store = ProgressStore();
  final attemptStore = AttemptStore();
  final certificateStore = CertificateStore();
  runApp(
    MainApp(
      store: store,
      progress: await store.load(),
      attemptStore: attemptStore,
      attempts: await attemptStore.load(),
      certificateStore: certificateStore,
      certificate: await certificateStore.load(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({
    super.key,
    required this.store,
    required this.progress,
    required this.attemptStore,
    required this.attempts,
    required this.certificateStore,
    required this.certificate,
  });

  final ProgressStore store;
  final List<LearningProgress> progress; // saved by an earlier run
  final AttemptStore attemptStore;
  final Map<String, List<QuizAttempt>> attempts; // by quiz id
  final CertificateStore certificateStore;
  final Certificate? certificate; // null = not earned yet

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AppShell(
        loadTopics: LessonRepository().loadTopics,
        progressStore: store,
        progress: progress,
        attemptStore: attemptStore,
        attempts: attempts,
        certificateStore: certificateStore,
        certificate: certificate,
      ),
    );
  }
}
