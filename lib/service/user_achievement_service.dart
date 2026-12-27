import 'package:traffic_law/model/achievement/certificate.dart';
import 'package:traffic_law/model/achievement/user_badge.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';

// Rewards a learner earns from quizzes: badges and the certificate.
class UserAchievementService {
  // EXP of the 1st, 2nd, ... correct answer in a row; the last value is the cap
  static const comboExp = [25, 50, 75, 100, 125];

  bool hasBadge(String quizId, List<UserBadge> earned) {
    return earned.any((badge) => badge.quizId == quizId);
  }

  // one badge per topic quiz; an existing badge is kept as it is
  List<UserBadge> awardBadge({
    required List<UserBadge> earned,
    required Quiz quiz,
    required QuizAttempt attempt,
    required DateTime earnedAt,
  }) {
    if (quiz.type != QuizType.topic) {
      throw ArgumentError('Quiz ${quiz.id} is not a topic quiz');
    }
    if (!quiz.isPassedBy(attempt)) {
      throw StateError('Attempt ${attempt.id} did not pass quiz ${quiz.id}');
    }
    if (hasBadge(quiz.id, earned)) return earned;
    return [
      ...earned,
      UserBadge(quizId: quiz.id, attemptId: attempt.id, earnedAt: earnedAt),
    ];
  }

  // the badge of every quiz that is done on the roadmap
  List<UserBadge> badgesOf(
    List<QuizPoint> points,
    List<LearningProgress> progress,
  ) {
    return [
      for (final point in points)
        for (final item in progress)
          if (item.pointId == point.id)
            UserBadge(
              quizId: point.quiz.id,
              attemptId: _firstPass(point.quiz)?.id,
              earnedAt: item.completedAt,
            ),
    ];
  }

  // helper : the attempt that earned the badge
  QuizAttempt? _firstPass(Quiz quiz) {
    for (final attempt in quiz.attempts) {
      if (quiz.isPassedBy(attempt)) return attempt;
    }
    return null;
  }

  Certificate issueCertificate({
    required Quiz exam,
    required QuizAttempt attempt,
    required String holderName,
    required DateTime issuedAt,
  }) {
    if (exam.type != QuizType.finalExam) {
      throw ArgumentError('Quiz ${exam.id} is not the final exam');
    }
    final name = holderName.trim();
    if (!Certificate.isNameAllowed(name)) {
      throw ArgumentError('Holder name is empty or not allowed');
    }
    if (!exam.isPassedBy(attempt)) {
      throw StateError('Attempt ${attempt.id} did not pass the final exam');
    }
    return Certificate(holderName: name, issuedAt: issuedAt);
  }

  // combo streak in question order; 0 if failed or final exam
  int attemptExp(Quiz quiz, QuizAttempt attempt) {
    if (quiz.type != QuizType.topic || !quiz.isPassedBy(attempt)) return 0;
    final correctIds = {
      for (final answer in attempt.answers)
        if (answer.isCorrect) answer.questionId,
    };
    var streak = 0;
    var exp = 0;
    for (final question in quiz.questions) {
      if (!correctIds.contains(question.id)) {
        streak = 0;
        continue;
      }
      streak++;
      exp +=
          comboExp[streak < comboExp.length ? streak - 1 : comboExp.length - 1];
    }
    return exp;
  }

  // best submitted attempt of each quiz, so retrying cannot farm EXP
  int totalExp(List<Quiz> quizzes) {
    var total = 0;
    for (final quiz in quizzes) {
      var best = 0;
      for (final attempt in quiz.attempts) {
        final exp = attemptExp(quiz, attempt);
        if (exp > best) best = exp;
      }
      total += best;
    }
    return total;
  }
}
