import 'package:traffic_law/model/quiz/question.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/model/quiz/user_answer.dart';

class QuizService {
  // check setup of quiz
  void validateQuiz(Quiz quiz) {
    if (quiz.questions.isEmpty) {
      throw ArgumentError('Quiz ${quiz.id} has no questions');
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
  
  // record startAt of quiz attempt
  QuizAttempt startAttempt({
    required String attemptId,
    required Quiz quiz,
    required DateTime startedAt,
  }) {
    validateQuiz(quiz);
    return QuizAttempt(id: attemptId, quizId: quiz.id, startedAt: startedAt);
  }
  
  // record one answer of a attampt on a quiz 
  QuizAttempt submitAnswer({
    required Quiz quiz,
    required QuizAttempt attempt,
    required String questionId,
    required String optionId,
    required DateTime answeredAt,
  }) {
    _requireSameQuiz(quiz, attempt);
    if (attempt.isSubmitted) {
      throw StateError('Attempt ${attempt.id} was already submitted');
    }
    _requireNotBeforeStart(attempt, answeredAt);
    if (isTimeUp(quiz, attempt, answeredAt)) {
      throw StateError('Time is up for attempt ${attempt.id}');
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

  // record submittedAt of attempt of a quick
  QuizAttempt submitQuiz({
    required Quiz quiz,
    required QuizAttempt attempt,
    required DateTime submittedAt,
  }) {
    _requireSameQuiz(quiz, attempt);
    if (attempt.isSubmitted) {
      throw StateError('Attempt ${attempt.id} was already submitted');
    }
    _requireNotBeforeStart(attempt, submittedAt);
    final questionIds = quiz.questions.map((q) => q.id).toSet();
    final answered = attempt.answers.map((a) => a.questionId).toSet();
    if (!questionIds.containsAll(answered)) {
      throw StateError('Attempt ${attempt.id} answers an unknown question');
    }
    // Unanswered questions are only allowed when time ran out; they count as wrong.
    if (answered.length != questionIds.length &&
        !isTimeUp(quiz, attempt, submittedAt)) {
      throw StateError('Every question must be answered before submitting');
    }
    return _copy(attempt, submittedAt: submittedAt);
  }
  
  // check if the attempt at a quiz is passed ( 80 or more)
  bool isPassed(Quiz quiz, QuizAttempt attempt) {
    _requireSameQuiz(quiz, attempt);
    final total = quiz.questions.length;
    if (total == 0 || !attempt.isSubmitted) return false;
    return attempt.correctCount * 100 >= Quiz.passPercent * total;
  }
  
  // returns the most recent finished try at a quiz
  QuizAttempt? latestAttempt(Quiz quiz) {
    for (final attempt in quiz.attempts.reversed) {
      if (attempt.isSubmitted) return attempt;
    }
    return null;
  }
  // review of question-asnwer of latesetReview
  List<UserAnswer> latestReview(Quiz quiz) {
    final attempt = latestAttempt(quiz);
    if (attempt == null) return const [];
    return [
      for (final question in quiz.questions)
        for (final answer in attempt.answers)
          if (answer.questionId == question.id) answer,
    ];
  }
  // recordAttempt
  Quiz recordAttempt(Quiz quiz, QuizAttempt attempt) {
    _requireSameQuiz(quiz, attempt);
    if (quiz.attempts.any((a) => a.id == attempt.id)) {
      throw ArgumentError('Attempt ${attempt.id} was already recorded');
    }
    return Quiz(
      id: quiz.id,
      learningPointId: quiz.learningPointId,
      type: quiz.type,
      questions: quiz.questions,
      attempts: [...quiz.attempts, attempt],
    );
  }
  // helper : throw an error if the attempt belongs to another quiz
  void _requireSameQuiz(Quiz quiz, QuizAttempt attempt) {
    if (attempt.quizId != quiz.id) {
      throw ArgumentError(
        'Attempt ${attempt.id} does not belong to quiz ${quiz.id}',
      );
    }
  }
  // helper : throw an error if the time is before the attempt start
  void _requireNotBeforeStart(QuizAttempt attempt, DateTime time) {
    if (time.isBefore(attempt.startedAt)) {
      throw ArgumentError('$time is before attempt ${attempt.id} started');
    }
  }
  
  // helper : find question 
  Question _question(Quiz quiz, String questionId) {
    for (final question in quiz.questions) {
      if (question.id == questionId) return question;
    }
    throw ArgumentError(
      'Question $questionId does not belong to quiz ${quiz.id}',
    );
  }
  // make a new attempt wit a changed answer list/finsis time and lock with the answer list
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
