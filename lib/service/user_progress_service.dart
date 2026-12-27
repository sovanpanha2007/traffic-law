import 'dart:math';

import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/model/quiz/question.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/model/quiz/user_answer.dart';

// Where a learner is in their learning: quizzes, finished points and the roadmap.
class UserProgressService {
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
    return QuizAttempt(id: attemptId, startedAt: startedAt);
  }

  // record one answer of a attampt on a quiz
  QuizAttempt submitAnswer({
    required Quiz quiz,
    required QuizAttempt attempt,
    required String questionId,
    required String optionId,
    required DateTime answeredAt,
  }) {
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
    return now.difference(attempt.startedAt) >= quiz.timeLimit;
  }

  // record submittedAt of attempt of a quick
  QuizAttempt submitQuiz({
    required Quiz quiz,
    required QuizAttempt attempt,
    required DateTime submittedAt,
  }) {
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
    if (quiz.attempts.any((a) => a.id == attempt.id)) {
      throw ArgumentError('Attempt ${attempt.id} was already recorded');
    }
    return withAttempts(quiz, [...quiz.attempts, attempt]);
  }

  // the same quiz with these attempts, e.g. the ones saved on the phone
  Quiz withAttempts(Quiz quiz, List<QuizAttempt> attempts) {
    return Quiz(
      id: quiz.id,
      type: quiz.type,
      imagePath: quiz.imagePath,
      questions: quiz.questions,
      attempts: attempts,
    );
  }

  // a quiz point whose quiz has its saved attempts (by quiz id)
  QuizPoint pointWithAttempts(
    QuizPoint point,
    Map<String, List<QuizAttempt>> attempts,
  ) {
    return QuizPoint(
      id: point.id,
      title: point.title,
      quiz: withAttempts(point.quiz, attempts[point.quiz.id] ?? const []),
    );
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
      startedAt: attempt.startedAt,
      submittedAt: submittedAt ?? attempt.submittedAt,
      answers: List.unmodifiable(answers ?? attempt.answers),
    );
  }

  // every card id in law order, the tapped card (startCardId) first
  List<String> startLessonRound(LessonPoint point, {String? startCardId}) {
    point.validate();
    if (startCardId != null && !point.hasCard(startCardId)) {
      throw ArgumentError(
        'Card $startCardId does not belong to lesson ${point.id}',
      );
    }
    return List.unmodifiable([
      ?startCardId,
      for (final card in point.cards)
        if (card.id != startCardId) card.id,
    ]);
  }

  // swipe right: the front card leaves the stack
  List<String> swipeKnow(List<String> stack) {
    _requireCard(stack);
    return List.unmodifiable(stack.skip(1));
  }

  // swipe left: the front card goes to the back of the stack
  List<String> swipeDontKnow(List<String> stack) {
    _requireCard(stack);
    return List.unmodifiable([...stack.skip(1), stack.first]);
  }

  // helper : a swipe needs a card on the stack
  void _requireCard(List<String> stack) {
    if (stack.isEmpty) throw StateError('No card left to swipe');
  }

  // helper to check if that point is completed
  bool isPointCompleted(String pointId, List<LearningProgress> progress) =>
      progress.any((p) => p.pointId == pointId);

  // records one lesson point as done, only once no card is left on the stack
  List<LearningProgress> completeLesson(
    List<LearningProgress> progress,
    LessonPoint point,
    List<String> stack,
    DateTime completedAt,
  ) {
    if (stack.isNotEmpty) return progress;
    if (isPointCompleted(point.id, progress)) return progress;
    return [
      ...progress,
      LearningProgress(pointId: point.id, completedAt: completedAt),
    ];
  }

  // record/add attempt only if it passed after each attempt's quiz
  List<LearningProgress> recordQuizResult({
    required List<LearningProgress> progress,
    required QuizPoint point,
    required QuizAttempt attempt,
    required DateTime completedAt,
  }) {
    if (!point.quiz.isPassedBy(attempt)) return progress;
    if (isPointCompleted(point.id, progress)) return progress;
    return [
      ...progress,
      LearningProgress(pointId: point.id, completedAt: completedAt),
    ];
  }

  // count all finished steps (lessons and quizzes) of given topics
  int completedPoints(
    List<LearningTopic> topics,
    List<LearningProgress> progress,
  ) {
    return _points(topics)
        .where((point) => isPointCompleted(point.id, progress))
        .length;
  }

  // helper
  int totalPoints(List<LearningTopic> topics) =>
      topics.fold(0, (total, topic) => total + topic.points.length);

  // calculate percentage of roadmap
  int roadmapPercent(
    List<LearningTopic> topics,
    List<LearningProgress> progress,
  ) {
    final total = totalPoints(topics);
    if (total == 0) return 0;
    // Rounds down so 100 only appears when every point is done.
    return completedPoints(topics, progress) * 100 ~/ total;
  }

  // check if the whole topic is completed
  bool isTopicCompleted(LearningTopic topic, List<LearningProgress> progress) {
    if (topic.points.isEmpty) return false;
    return topic.points.every((point) => isPointCompleted(point.id, progress));
  }

  // can the learner open this point? The roadmap is one path through all topics:
  // the first point, a finished one, or the one right after a finished one
  bool isAvailable(
    List<LearningTopic> topics,
    LearningPoint point,
    List<LearningProgress> progress,
  ) {
    final points = _points(topics);
    final index = points.indexWhere((p) => p.id == point.id);
    if (index < 0) {
      throw ArgumentError('Point ${point.id} is not on the roadmap');
    }
    if (index == 0 || isPointCompleted(point.id, progress)) {
      return true;
    }
    return isPointCompleted(points[index - 1].id, progress);
  }

  // the final certificate opens once every quiz is passed
  bool isFinalAvailable(
    List<LearningTopic> topics,
    List<LearningProgress> progress,
  ) {
    final quizzes = _points(topics).whereType<QuizPoint>();
    return quizzes.isNotEmpty &&
        quizzes.every((quiz) => isPointCompleted(quiz.id, progress));
  }

  // the final exam: random questions from all quizzes, a new set on each call
  Quiz buildExam(List<LearningTopic> topics, Random random) {
    final questions = [
      for (final point in _points(topics).whereType<QuizPoint>())
        ...point.quiz.questions,
    ]..shuffle(random);
    return Quiz(
      id: 'final-exam',
      type: QuizType.finalExam,
      questions: List.unmodifiable(questions.take(Quiz.finalExamSize)),
    );
  }

  // check availbality of next point
  LearningPoint? nextAvailablePoint(
    List<LearningTopic> topics,
    List<LearningProgress> progress,
  ) {
    for (final point in _points(topics)) {
      if (!isPointCompleted(point.id, progress) &&
          isAvailable(topics, point, progress)) {
        return point;
      }
    }
    return null;
  }

  // the lesson right before a quiz, null when there is none
  LessonPoint? lessonBefore(List<LearningTopic> topics, QuizPoint quiz) {
    final points = _points(topics);
    final index = points.indexWhere((p) => p.id == quiz.id);
    if (index < 0) {
      throw ArgumentError('Point ${quiz.id} is not on the roadmap');
    }
    if (index == 0) return null;
    final before = points[index - 1];
    return before is LessonPoint ? before : null;
  }

  // every quiz of the roadmap in order, with its saved attempts
  List<QuizPoint> quizPoints(
    List<LearningTopic> topics,
    Map<String, List<QuizAttempt>> attempts,
  ) {
    return [
      for (final point in _points(topics).whereType<QuizPoint>())
        pointWithAttempts(point, attempts),
    ];
  }

  // helper : every point of the roadmap in order
  List<LearningPoint> _points(List<LearningTopic> topics) => [
    for (final topic in topics) ...topic.points,
  ];
}
