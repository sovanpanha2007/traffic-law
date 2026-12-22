import 'package:traffic_law/model/learning/known_card.dart';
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
    _requireUniqueIds(quiz.questions.map((q) => q.id), 'question id');
    for (final question in quiz.questions) {
      if (question.options.isEmpty) {
        throw ArgumentError('Question ${question.id} has no options');
      }
      _requireUniqueIds(
        question.options.map((o) => o.id),
        'option id in question ${question.id}:',
      );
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
    return Quiz(
      id: quiz.id,
      type: quiz.type,
      questions: quiz.questions,
      attempts: [...quiz.attempts, attempt],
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

  // check setup of lesson
  void validateLesson(LessonPoint point) =>
      _requireUniqueIds(point.cards.map((c) => c.id), 'card id');

  bool isCardKnown(LessonPoint point, String cardId, List<KnownCard> known) =>
      known.any((k) => k.pointId == point.id && k.cardId == cardId);

  // finished = every card known; a lesson with no cards is finished at once
  bool isLessonFinished(LessonPoint point, List<KnownCard> known) =>
      point.cards.every((card) => isCardKnown(point, card.id, known));

  // card ids still to learn, in law order
  List<String> startLessonRound(LessonPoint point, List<KnownCard> known) {
    validateLesson(point);
    return List.unmodifiable([
      for (final card in point.cards)
        if (!isCardKnown(point, card.id, known)) card.id,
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

  // record one card as known, never twice (the lesson is validated in startLessonRound)
  List<KnownCard> markCardKnown({
    required List<KnownCard> known,
    required LessonPoint point,
    required String cardId,
    required DateTime knownAt,
  }) {
    if (!point.cards.any((c) => c.id == cardId)) {
      throw ArgumentError('Card $cardId does not belong to lesson ${point.id}');
    }
    if (isCardKnown(point, cardId, known)) return known;
    return List.unmodifiable([
      ...known,
      KnownCard(pointId: point.id, cardId: cardId, knownAt: knownAt),
    ]);
  }

  // "known N of M": N here, M is point.cards.length
  int knownCardCount(LessonPoint point, List<KnownCard> known) =>
      point.cards.where((c) => isCardKnown(point, c.id, known)).length;

  // helper : throw on the first repeated id, e.g. what = 'card id'
  void _requireUniqueIds(Iterable<String> ids, String what) {
    final seen = <String>{};
    for (final id in ids) {
      if (!seen.add(id)) throw ArgumentError('Duplicate $what $id');
    }
  }

  // helper : a swipe needs a card on the stack
  void _requireCard(List<String> stack) {
    if (stack.isEmpty) throw StateError('No card left to swipe');
  }

  // helper to check if that point is completed
  bool isPointCompleted(String pointId, List<LearningProgress> progress) =>
      progress.any((p) => p.pointId == pointId);

  // records one lesson point as done, only once every card is known
  List<LearningProgress> completeLesson(
    List<LearningProgress> progress,
    LessonPoint point,
    List<KnownCard> known,
    DateTime completedAt,
  ) {
    if (!isLessonFinished(point, known)) return progress;
    return _addProgress(progress, point.id, completedAt);
  }

  // record/add attempt only if it passed after each attempt's quiz
  List<LearningProgress> recordQuizResult({
    required List<LearningProgress> progress,
    required QuizPoint point,
    required QuizAttempt attempt,
    required DateTime completedAt,
  }) {
    if (!point.quiz.isPassedBy(attempt)) return progress;
    return _addProgress(progress, point.id, completedAt);
  }

  // helper : one progress record per point, never twice
  List<LearningProgress> _addProgress(
    List<LearningProgress> progress,
    String pointId,
    DateTime completedAt,
  ) {
    if (isPointCompleted(pointId, progress)) return progress;
    return [
      ...progress,
      LearningProgress(pointId: pointId, completedAt: completedAt),
    ];
  }

  // count all finished steps (lessons and quizzes) of given topics
  int completedPoints(
    List<LearningTopic> topics,
    List<LearningProgress> progress,
  ) {
    return topics
        .expand((topic) => topic.points)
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

  //helper : (can the learner open this step???) for nextAvailable
  bool isAvailable(
    LearningTopic topic,
    LearningPoint point,
    List<LearningProgress> progress,
  ) {
    final index = topic.points.indexWhere((p) => p.id == point.id);
    if (index < 0) {
      throw ArgumentError(
        'Point ${point.id} does not belong to topic ${topic.id}',
      );
    }
    if (index == 0 || isPointCompleted(point.id, progress)) {
      return true;
    }
    return isPointCompleted(topic.points[index - 1].id, progress);
  }

  // check availbality of next point
  LearningPoint? nextAvailablePoint(
    LearningTopic topic,
    List<LearningProgress> progress,
  ) {
    for (final point in topic.points) {
      if (!isPointCompleted(point.id, progress) &&
          isAvailable(topic, point, progress)) {
        return point;
      }
    }
    return null;
  }
}
