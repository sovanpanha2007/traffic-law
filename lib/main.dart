import 'package:flutter/material.dart';

import 'data/lesson_repository.dart';
import 'ui/screens/shell/app_shell.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AppShell(loadTopics: LessonRepository().loadTopics),
    );
  }
}
