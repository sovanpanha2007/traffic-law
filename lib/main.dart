import 'package:flutter/material.dart';

import 'data/lesson_repository.dart';
import 'ui/screens/roadmap/roadmap_screen.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: RoadmapScreen(loadTopics: LessonRepository().loadTopics),
    );
  }
}
