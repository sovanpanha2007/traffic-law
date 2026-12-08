import 'package:traffic_law/model/question.dart';
import 'package:traffic_law/model/quiz.dart';
import 'package:traffic_law/model/quiz_attempt.dart';
import 'package:traffic_law/model/user_answer.dart';

class QuizService {
  void validateQuiz(Quiz quiz) {
    if (quiz.passPercent < 0 || quiz.passPercent > 100) {
      throw ArgumentError('passPercent must be between 0 and 100');
    }
    final seen = <String>{};
    for (final question in quiz.questions) {
      if (!seen.add(question.id)) {
        throw ArgumentError('Duplicate question id ${question.id}');
      }
      if (question.options.isEmpty) {
        throw ArgumentError('Question ${question.id} has no options');
      }
      final optionIds = question.options.map((o) => o.id).toSet();
      if (optionIds.length != question.options.length) {
        throw ArgumentError('Duplicate option id in question ${question.id}');
      }
      if (!question.options.any((o) => o.id == question.correctOptionId)) {
        throw ArgumentError(
          'Correct option ${question.correctOptionId} is missing from question ${question.id}',
        );
      }
    }
  }

  QuizAttempt startAttempt({
    required String attemptId,
    required Quiz quiz,
    required DateTime startedAt,
  }) {
    validateQuiz(quiz);
    return QuizAttempt(id: attemptId, quizId: quiz.id, startedAt: startedAt);
  }

  QuizAttempt submitAnswer({
    required Quiz quiz,
    required QuizAttempt attempt,
    required String questionId,
    required String optionId,
  }) {
    _requireSameQuiz(quiz, attempt);
    if (attempt.isSubmitted) {
      throw StateError('Attempt ${attempt.id} was already submitted');
    }
    final question = _question(quiz, questionId);
    if (!question.options.any((o) => o.id == optionId)) {
      throw ArgumentError(
        'Option $optionId does not belong to question $questionId',
      );
    }
    final answer = UserAnswer(
      questionId: questionId,
      selectedOptionId: optionId,
      isCorrect: optionId == question.correctOptionId,
    );
    final answers = [
      ...attempt.answers.where((a) => a.questionId != questionId),
      answer,
    ];
    return _copy(attempt, answers: answers);
  }

  bool isTimeUp(Quiz quiz, QuizAttempt attempt, DateTime now) {
    _requireSameQuiz(quiz, attempt);
    return now.difference(attempt.startedAt) >= quiz.timeLimit;
  }

  QuizAttempt submitQuiz({
    required Quiz quiz,
    required QuizAttempt attempt,
    required DateTime submittedAt,
  }) {
    _requireSameQuiz(quiz, attempt);
    if (attempt.isSubmitted) {
      throw StateError('Attempt ${attempt.id} was already submitted');
    }
    final answered = attempt.answers.map((a) => a.questionId).toSet();
    if (attempt.answers.length != quiz.questions.length ||
        !quiz.questions.every((q) => answered.contains(q.id))) {
      throw StateError('Every question must be answered before submitting');
    }
    return _copy(attempt, submittedAt: submittedAt);
  }

  int calculateScore(QuizAttempt attempt) => attempt.correctCount;

  bool isPassed(Quiz quiz, QuizAttempt attempt) {
    _requireSameQuiz(quiz, attempt);
    final total = quiz.questions.length;
    if (total == 0 || !attempt.isSubmitted) return false;
    return attempt.correctCount * 100 >= quiz.passPercent * total;
  }

  QuizAttempt? getLatestAttempt(Quiz quiz) {
    for (final attempt in quiz.attempts.reversed) {
      if (attempt.isSubmitted) return attempt;
    }
    return null;
  }

  List<UserAnswer> getLatestReview(Quiz quiz) {
    final attempt = getLatestAttempt(quiz);
    if (attempt == null) return const [];
    return [
      for (final question in quiz.questions)
        for (final answer in attempt.answers)
          if (answer.questionId == question.id) answer,
    ];
  }

  Quiz recordAttempt(Quiz quiz, QuizAttempt attempt) {
    _requireSameQuiz(quiz, attempt);
    if (quiz.attempts.any((a) => a.id == attempt.id)) {
      throw ArgumentError('Attempt ${attempt.id} was already recorded');
    }
    return Quiz(
      id: quiz.id,
      learningPointId: quiz.learningPointId,
      type: quiz.type,
      passPercent: quiz.passPercent,
      timeLimit: quiz.timeLimit,
      questions: quiz.questions,
      attempts: [...quiz.attempts, attempt],
    );
  }

  void _requireSameQuiz(Quiz quiz, QuizAttempt attempt) {
    if (attempt.quizId != quiz.id) {
      throw ArgumentError(
        'Attempt ${attempt.id} does not belong to quiz ${quiz.id}',
      );
    }
  }

  Question _question(Quiz quiz, String questionId) {
    for (final question in quiz.questions) {
      if (question.id == questionId) return question;
    }
    throw ArgumentError(
      'Question $questionId does not belong to quiz ${quiz.id}',
    );
  }

  QuizAttempt _copy(
    QuizAttempt attempt, {
    DateTime? submittedAt,
    List<UserAnswer>? answers,
  }) {
    return QuizAttempt(
      id: attempt.id,
      quizId: attempt.quizId,
      startedAt: attempt.startedAt,
      submittedAt: submittedAt ?? attempt.submittedAt,
      answers: List.unmodifiable(answers ?? attempt.answers),
    );
  }
}
