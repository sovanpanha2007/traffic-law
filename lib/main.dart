import 'package:flutter/material.dart';

import 'data/certificate_store.dart';
import 'data/lesson_repository.dart';
import 'data/progress_store.dart';
import 'model/achievement/certificate.dart';
import 'model/learning/learning_progress.dart';
import 'ui/screens/shell/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ProgressStore();
  final certificateStore = CertificateStore();
  runApp(
    MainApp(
      store: store,
      progress: await store.load(),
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
    required this.certificateStore,
    required this.certificate,
  });

  final ProgressStore store;
  final List<LearningProgress> progress; // saved by an earlier run
  final CertificateStore certificateStore;
  final Certificate? certificate; // null = not earned yet

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AppShell(
        loadTopics: LessonRepository().loadTopics,
        store: store,
        progress: progress,
        certificateStore: certificateStore,
        certificate: certificate,
      ),
    );
  }
}
