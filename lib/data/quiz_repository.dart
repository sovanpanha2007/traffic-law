import 'dart:convert';

import 'package:flutter/services.dart';

import '../model/quiz/quiz.dart';

// Loads the quiz from the bundled json asset.
class QuizRepository {
  Future<Quiz> loadQuiz() async {
    final text = await rootBundle.loadString('assets/data/quizzes.json');
    return Quiz.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }
}
