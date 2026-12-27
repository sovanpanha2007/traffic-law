import 'package:flutter/material.dart';

import 'data/lesson_repository.dart';
import 'data/progress_store.dart';
import 'model/learning/learning_progress.dart';
import 'ui/screens/shell/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ProgressStore();
  runApp(MainApp(store: store, progress: await store.load()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.store, required this.progress});

  final ProgressStore store;
  final List<LearningProgress> progress; // saved by an earlier run

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AppShell(
        loadTopics: LessonRepository().loadTopics,
        store: store,
        progress: progress,
      ),
    );
  }
}
