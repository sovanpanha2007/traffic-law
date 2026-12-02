import 'dart:math';

import 'package:traffic_law/model/question.dart';
import 'package:traffic_law/model/quiz.dart';
import 'package:traffic_law/model/quiz_result.dart';

class QuizService {
  static const double weakThresholdPercent = 70;

  // Business rule: is the selected option the correct one?
  bool isCorrect(Question question, int selectedIndex) =>
      selectedIndex == question.correctOptionIndex;

  // Grade a finished quiz. Validation: every question answered + index in range.
  QuizResult gradeQuiz({
    required int id,
    required List<Question> questions,
    required Map<int, int> answers, // questionId -> selectedIndex
    required DateTime date,
  }) {
    var score = 0;
    for (final q in questions) {
      final idx = answers[q.id];
      if (idx == null) {
        throw ArgumentError('Question ${q.id} was not answered');
      }
      if (idx < 0 || idx >= q.options.length) {
        throw ArgumentError('Invalid answer index $idx for question ${q.id}');
      }
      if (idx == q.correctOptionIndex) score++;
    }
    return QuizResult(
      id: id,
      score: score,
      totalQuestions: questions.length,
      date: date,
    );
  }

  // Record a result onto a quiz (immutable rebuild).
  Quiz recordResult(Quiz quiz, QuizResult result) {
    final results = [...quiz.results, result];
    if (quiz is SignQuiz) {
      return SignQuiz(
        id: quiz.id,
        topicId: quiz.topicId,
        questions: quiz.questions,
        results: results,
      );
    } else if (quiz is LawQuiz) {
      return LawQuiz(
        id: quiz.id,
        topicId: quiz.topicId,
        questions: quiz.questions,
        results: results,
      );
    }
    throw ArgumentError('Unknown quiz type');
  }

  // Combine questions from many quizzes (for "All quiz" mode).
  List<Question> combineQuestions(List<Quiz> quizzes) {
    final all = <Question>[];
    for (final quiz in quizzes) {
      if (quiz is SignQuiz) {
        all.addAll(quiz.questions);
      } else if (quiz is LawQuiz) {
        all.addAll(quiz.questions);
      }
    }
    return all;
  }

  // Business rule: weak topic when latest score is under 70%.
  bool isWeak(QuizResult result) {
    if (result.totalQuestions == 0) return false;
    return (result.score / result.totalQuestions * 100) < weakThresholdPercent;
  }

  // The most recent attempt (for the "last time" dashboard).
  QuizResult? latestResult(Quiz quiz) =>
      quiz.results.isEmpty ? null : quiz.results.last;

  // Latest score as a whole-number percent (0 when no attempts yet).
  int topicScorePercent(Quiz quiz) {
    final latest = latestResult(quiz);
    if (latest == null || latest.totalQuestions == 0) return 0;
    return (latest.score / latest.totalQuestions * 100).round();
  }

  // Return the questions in a random order (a new list, original unchanged).
  List<Question> shuffleQuestions(List<Question> questions) =>
      List.of(questions)..shuffle(Random());
}
