import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/achievement/certificate.dart';
import 'package:traffic_law/model/achievement/user_badge.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/service/user_achievement_service.dart';
import 'package:traffic_law/service/user_progress_service.dart';

import '../support/fixtures.dart';

void main() {
  final service = UserAchievementService();
  final earnedAt = DateTime(2026, 12, 9);

  Quiz buildExam() {
    final quiz = buildQuiz(id: 'exam');
    return Quiz(
      id: quiz.id,
      type: QuizType.finalExam,
      questions: quiz.questions,
    );
  }

  group('hasBadge', () {
    test('is true only for an earned quiz', () {
      final earned = [
        UserBadge(quizId: 'quiz_1', attemptId: 'attempt_0', earnedAt: earnedAt),
      ];

      expect(service.hasBadge('quiz_1', earned), isTrue);
      expect(service.hasBadge('quiz_2', earned), isFalse);
    });

    test('is false for an empty list', () {
      expect(service.hasBadge('quiz_1', const []), isFalse);
    });
  });

  group('awardBadge', () {
    test('adds a badge for a passed topic quiz', () {
      final quiz = buildQuiz();

      final badges = service.awardBadge(
        earned: const [],
        quiz: quiz,
        attempt: answerAll(quiz, correct: 4),
        earnedAt: earnedAt,
      );

      expect(badges.single.quizId, 'quiz_1');
      expect(badges.single.attemptId, 'attempt_1');
      expect(badges.single.earnedAt, earnedAt);
    });

    test('throws when the attempt failed', () {
      final quiz = buildQuiz();

      expect(
        () => service.awardBadge(
          earned: const [],
          quiz: quiz,
          attempt: answerAll(quiz, correct: 2),
          earnedAt: earnedAt,
        ),
        throwsStateError,
      );
    });

    test('throws for the final exam', () {
      final exam = buildExam();

      expect(
        () => service.awardBadge(
          earned: const [],
          quiz: exam,
          attempt: answerAll(exam, correct: 4),
          earnedAt: earnedAt,
        ),
        throwsArgumentError,
      );
    });

    test('exactly 80% earns the badge', () {
      final quiz = buildQuiz(questionCount: 5);

      final badges = service.awardBadge(
        earned: const [],
        quiz: quiz,
        attempt: answerAll(quiz, correct: 4),
        earnedAt: earnedAt,
      );

      expect(badges, hasLength(1));
    });

    test('keeps the existing badge and does not add a second one', () {
      final quiz = buildQuiz();
      final first = [
        UserBadge(quizId: 'quiz_1', attemptId: 'attempt_0', earnedAt: earnedAt),
      ];

      final badges = service.awardBadge(
        earned: first,
        quiz: quiz,
        attempt: answerAll(quiz, correct: 4),
        earnedAt: DateTime(2026, 12, 20),
      );

      expect(badges, hasLength(1));
      expect(badges.single.attemptId, 'attempt_0');
      expect(badges.single.earnedAt, earnedAt);
    });

    test('does not change the input list', () {
      final quiz = buildQuiz();
      final earned = <UserBadge>[];

      service.awardBadge(
        earned: earned,
        quiz: quiz,
        attempt: answerAll(quiz, correct: 4),
        earnedAt: earnedAt,
      );

      expect(earned, isEmpty);
    });
  });

  group('issueCertificate', () {
    test('issues a certificate for a passed final exam', () {
      final exam = buildExam();

      final certificate = service.issueCertificate(
        exam: exam,
        attempt: answerAll(exam, correct: 4),
        holderName: 'Sok',
        issuedAt: earnedAt,
      );

      expect(certificate.holderName, 'Sok');
      expect(certificate.issuedAt, earnedAt);
    });

    test('throws when the attempt failed', () {
      final exam = buildExam();

      expect(
        () => service.issueCertificate(
          exam: exam,
          attempt: answerAll(exam, correct: 2),
          holderName: 'Sok',
          issuedAt: earnedAt,
        ),
        throwsStateError,
      );
    });

    test('throws for a topic quiz', () {
      final quiz = buildQuiz();

      expect(
        () => service.issueCertificate(
          exam: quiz,
          attempt: answerAll(quiz, correct: 4),
          holderName: 'Sok',
          issuedAt: earnedAt,
        ),
        throwsArgumentError,
      );
    });

    test('throws for a name that is empty or not allowed', () {
      final exam = buildExam();
      final attempt = answerAll(exam, correct: 4);

      for (final name in ['', '   ', 'Sok1']) {
        expect(
          () => service.issueCertificate(
            exam: exam,
            attempt: attempt,
            holderName: name,
            issuedAt: earnedAt,
          ),
          throwsArgumentError,
        );
      }
    });

    test('allows English names only, up to 40 characters', () {
      final long = 'a' * Certificate.maxNameLength;
      for (final name in ["O'Neil", 'Anne-Marie', 'Sok D.', ' Sok ', long]) {
        expect(Certificate.isNameAllowed(name), isTrue, reason: name);
      }
      for (final name in ['', ' ', '.', "-'", 'សុខ', 'Sok1', '${long}a']) {
        expect(Certificate.isNameAllowed(name), isFalse, reason: name);
      }
    });

    test('trims the name', () {
      final exam = buildExam();

      final certificate = service.issueCertificate(
        exam: exam,
        attempt: answerAll(exam, correct: 4),
        holderName: '  Sok  ',
        issuedAt: earnedAt,
      );

      expect(certificate.holderName, 'Sok');
    });
  });

  // pattern like '✓✓✗✓': one mark per question, in order
  QuizAttempt answerPattern(Quiz quiz, String pattern) {
    final progress = UserProgressService();
    var attempt = progress.startAttempt(
      attemptId: 'attempt_1',
      quiz: quiz,
      startedAt: startedAt,
    );
    for (var i = 0; i < pattern.length; i++) {
      attempt = progress.submitAnswer(
        quiz: quiz,
        attempt: attempt,
        questionId: quiz.questions[i].id,
        optionId: pattern[i] == '✓' ? 'a' : 'b',
        answeredAt: startedAt,
      );
    }
    return progress.submitQuiz(
      quiz: quiz,
      attempt: attempt,
      submittedAt: submittedAt,
    );
  }

  group('attemptExp', () {
    final quiz = buildQuiz(questionCount: 10);

    test('full streak gives full EXP', () {
      expect(service.attemptExp(quiz, answerPattern(quiz, '✓✓✓✓✓✓✓✓✓✓')), 1000);
    });

    test('a wrong answer gives 0 and resets the streak', () {
      expect(service.attemptExp(quiz, answerPattern(quiz, '✓✓✓✓✗✓✓✓✓✓')), 625);
      expect(service.attemptExp(quiz, answerPattern(quiz, '✓✓✓✓✓✓✓✓✓✗')), 875);
    });

    test('an unanswered question counts as wrong', () {
      expect(service.attemptExp(quiz, answerPattern(quiz, '✓✓✓✓✓✓✓✓✓')), 875);
    });

    test('streak is capped at the fifth value', () {
      final long = buildQuiz(questionCount: 20);

      expect(service.attemptExp(long, answerPattern(long, '✓' * 20)), 2250);
    });

    test('a failed attempt gives 0', () {
      expect(service.attemptExp(quiz, answerPattern(quiz, '✗✗✗✓✓✓✓✓✓✓')), 0);
    });

    test('exactly 80% passes and counts', () {
      final five = buildQuiz(questionCount: 5);

      expect(service.attemptExp(five, answerPattern(five, '✓✓✓✓✗')), 250);
    });

    test('the final exam gives 0', () {
      final exam = buildExam();

      expect(service.attemptExp(exam, answerAll(exam, correct: 4)), 0);
    });

    test('an attempt that is not submitted gives 0', () {
      final attempt = QuizAttempt(id: 'a', startedAt: startedAt);

      expect(service.attemptExp(quiz, attempt), 0);
    });
  });

  group('totalExp', () {
    final base = buildQuiz(questionCount: 4);

    Quiz withAttempts(String id, List<QuizAttempt> attempts) =>
        Quiz(id: id, questions: base.questions, attempts: attempts);

    test('adds the best attempt of each quiz', () {
      final one = withAttempts('q1', [
        answerPattern(base, '✓✓✗✓'), // failed: 0
        answerPattern(base, '✓✓✓✓'), // 250
        answerPattern(base, '✓✓✓✗'), // 150, lower
      ]);
      final two = withAttempts('q2', [answerPattern(base, '✓✓✓✓')]);

      expect(service.totalExp([one, two]), 500);
    });

    test('is 0 with no quizzes or no attempts', () {
      expect(service.totalExp(const []), 0);
      expect(service.totalExp([withAttempts('q1', const [])]), 0);
    });
  });
}
