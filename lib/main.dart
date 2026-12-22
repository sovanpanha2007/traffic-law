import 'package:flutter/material.dart';

import 'data/quiz_repository.dart';
import 'model/quiz/quiz.dart';
import 'ui/screens/quiz/dashboard/quiz_dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final quiz = await QuizRepository().loadQuiz();
  runApp(MainApp(quiz: quiz));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.quiz});

  final Quiz quiz;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: QuizDashboardScreen(quiz: quiz),
    );
  }
}
