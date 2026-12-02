import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/question.dart';
import 'package:traffic_law/model/quiz.dart';
import 'package:traffic_law/model/quiz_result.dart';
import 'package:traffic_law/service/quiz_service.dart';

void main() {
  final service = QuizService();

  LawQuestion lawQuestion(int id, int correctIndex) => LawQuestion(
        id: id,
        text: 'Question $id',
        options: const ['a', 'b', 'c'],
        correctOptionIndex: correctIndex,
      );

  SignQuestion signQuestion(int id, int correctIndex) => SignQuestion(
        id: id,
        text: 'Sign question $id',
        options: const ['a', 'b'],
        correctOptionIndex: correctIndex,
        imgPath: 'assets/images/sign$id.png',
      );

  QuizResult result(int id, int score, int total) => QuizResult(
        id: id,
        score: score,
        totalQuestions: total,
        date: DateTime(2026, 12, 2),
      );

  group('isCorrect', () {
    test('returns true for the correct index and false otherwise', () {
      final q = lawQuestion(1, 1);
      expect(service.isCorrect(q, 1), isTrue);
      expect(service.isCorrect(q, 0), isFalse);
      expect(service.isCorrect(q, 2), isFalse);
    });
  });

  group('gradeQuiz', () {
    test('normal: counts all correct answers', () {
      final questions = [lawQuestion(1, 1), lawQuestion(2, 0), lawQuestion(3, 2)];
      final r = service.gradeQuiz(
        id: 1,
        questions: questions,
        answers: {1: 1, 2: 0, 3: 2},
        date: DateTime(2026, 12, 2),
      );
      expect(r.score, 3);
      expect(r.totalQuestions, 3);
    });

    test('normal: counts all wrong answers as zero', () {
      final questions = [lawQuestion(1, 1), lawQuestion(2, 0)];
      final r = service.gradeQuiz(
        id: 1,
        questions: questions,
        answers: {1: 0, 2: 1},
        date: DateTime(2026, 12, 2),
      );
      expect(r.score, 0);
      expect(r.totalQuestions, 2);
    });

    test('invalid: throws when a question is not answered', () {
      final questions = [lawQuestion(1, 1), lawQuestion(2, 0)];
      expect(
        () => service.gradeQuiz(
          id: 1,
          questions: questions,
          answers: {1: 1}, // question 2 missing
          date: DateTime(2026, 12, 2),
        ),
        throwsArgumentError,
      );
    });

    test('invalid: throws when an answer index is out of range', () {
      final questions = [lawQuestion(1, 1)];
      expect(
        () => service.gradeQuiz(
          id: 1,
          questions: questions,
          answers: {1: 9}, // only 3 options (0..2)
          date: DateTime(2026, 12, 2),
        ),
        throwsArgumentError,
      );
    });

    test('boundary: empty question list gives score 0 and total 0', () {
      final r = service.gradeQuiz(
        id: 1,
        questions: const [],
        answers: const {},
        date: DateTime(2026, 12, 2),
      );
      expect(r.score, 0);
      expect(r.totalQuestions, 0);
    });
  });

  group('recordResult', () {
    test('normal: adds a result without changing the original quiz', () {
      final quiz = SignQuiz(id: 1, topicId: 1, questions: [signQuestion(1, 0)]);
      final updated = service.recordResult(quiz, result(1, 1, 1));

      expect(updated.results.length, 1);
      expect(updated.results.single.score, 1);
      expect(quiz.results.length, 0); // original unchanged (immutable)
    });

    test('normal: appends to an existing history', () {
      final quiz = SignQuiz(
        id: 1,
        topicId: 1,
        questions: [signQuestion(1, 0)],
        results: [result(1, 0, 1)],
      );
      final updated = service.recordResult(quiz, result(2, 1, 1));

      expect(updated.results.length, 2);
      expect(updated.results.last.id, 2);
    });
  });

  group('combineQuestions', () {
    test('normal: merges sign and law questions into one list', () {
      final sign = SignQuiz(id: 1, topicId: 1, questions: [signQuestion(1, 0), signQuestion(2, 1)]);
      final law = LawQuiz(id: 2, topicId: 2, questions: [lawQuestion(3, 0)]);

      final all = service.combineQuestions([sign, law]);

      expect(all.length, 3);
      expect(all.map((q) => q.id).toSet(), {1, 2, 3});
    });
  });

  group('isWeak', () {
    test('true when under 70%', () {
      expect(service.isWeak(result(1, 6, 10)), isTrue); // 60%
    });

    test('false at exactly 70%', () {
      expect(service.isWeak(result(1, 7, 10)), isFalse); // 70%
    });

    test('boundary: false when there are no questions (no division by zero)', () {
      expect(service.isWeak(result(1, 0, 0)), isFalse);
    });
  });

  group('latestResult', () {
    test('normal: returns the most recent attempt', () {
      final quiz = SignQuiz(
        id: 1,
        topicId: 1,
        questions: [signQuestion(1, 0)],
        results: [result(1, 4, 10), result(2, 8, 10)],
      );
      expect(service.latestResult(quiz)!.id, 2);
    });

    test('boundary: returns null when there is no history', () {
      final quiz = SignQuiz(id: 1, topicId: 1, questions: [signQuestion(1, 0)]);
      expect(service.latestResult(quiz), isNull);
    });
  });

  group('topicScorePercent', () {
    test('normal: rounds the latest score to a whole number', () {
      final quiz = SignQuiz(
        id: 1,
        topicId: 1,
        questions: [signQuestion(1, 0)],
        results: [result(1, 2, 3)], // 66.67% -> 67
      );
      expect(service.topicScorePercent(quiz), 67);
    });

    test('boundary: returns 0 when there is no history', () {
      final quiz = SignQuiz(id: 1, topicId: 1, questions: [signQuestion(1, 0)]);
      expect(service.topicScorePercent(quiz), 0);
    });
  });

  group('shuffleQuestions', () {
    test('normal: returns the same questions in a new list, original unchanged', () {
      final original = [lawQuestion(1, 0), lawQuestion(2, 1), lawQuestion(3, 0)];
      final shuffled = service.shuffleQuestions(original);

      expect(shuffled.length, original.length);
      expect(shuffled.map((q) => q.id).toSet(), {1, 2, 3});
      expect(original.map((q) => q.id).toList(), [1, 2, 3]); // untouched
      expect(identical(shuffled, original), isFalse); // a new list
    });
  });
}
