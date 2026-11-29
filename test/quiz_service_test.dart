import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/question.dart';
import 'package:traffic_law/model/quiz.dart';
import 'package:traffic_law/service/quiz_service.dart';

import 'test_data.dart';

void main() {
  final service = QuizService();

  test('T1 normal: a quiz with all correct answers scores full marks', () {
    final quiz = service.startTopicQuiz('speed', makeQuestions('speed', 3));
    for (var i = 0; i < 3; i++) {
      service.answer(quiz, 0);
    }
    final results = service.finish(quiz)!;

    expect(results, hasLength(1));
    expect(results.single.score, 3);
    expect(results.single.total, 3);
    expect(results.single.wrongQuestionIds, isEmpty);
  });

  test('T2 normal: wrong answers are recorded by question ID', () {
    final quiz = service.startTopicQuiz('speed', makeQuestions('speed', 3));
    service.answer(quiz, 0);
    service.answer(quiz, 1);
    service.answer(quiz, 0);
    final result = service.finish(quiz)!.single;

    expect(result.wrongQuestionIds, ['speed2']);
    expect(result.correctQuestionIds, ['speed1', 'speed3']);
  });

  test('T3 invalid: a question with correctIndex outside its options is rejected', () {
    expect(
      () => Question(
        id: 'bad',
        topicId: 'speed',
        text: 'Bad',
        options: const ['A', 'B'],
        correctIndex: 5,
        explanation: 'None',
      ),
      throwsArgumentError,
    );
  });

  test('T4 invalid: answering after the quiz is finished is rejected', () {
    final quiz = service.startTopicQuiz('speed', makeQuestions('speed', 1));
    service.answer(quiz, 0);

    expect(() => service.answer(quiz, 0), throwsStateError);
  });

  test('T5 invalid: starting a quiz on a topic with no questions is rejected (R1)', () {
    expect(
      () => service.startTopicQuiz('parking', makeQuestions('speed', 3)),
      throwsArgumentError,
    );
  });

  test('T6 invalid: an answer index outside the options is rejected', () {
    final quiz = service.startTopicQuiz('speed', makeQuestions('speed', 1));

    expect(() => service.answer(quiz, 3), throwsRangeError);
  });

  test('T7 boundary: finish returns null while questions are still unanswered', () {
    final quiz = service.startTopicQuiz('speed', makeQuestions('speed', 2));
    service.answer(quiz, 0);

    expect(service.finish(quiz), isNull);
  });

  test('T8 multi-entity: a practice quiz across two topics gives one result per topic', () {
    final all = [...makeQuestions('speed', 2), ...makeQuestions('parking', 2)];
    final quiz = service.startPracticeQuiz(all, ['speed1', 'parking2']);
    service.answer(quiz, 0);
    service.answer(quiz, 1);
    final results = service.finish(quiz)!;

    expect(results.map((r) => r.topicId), ['speed', 'parking']);
    expect(results[0].score, 1);
    expect(results[1].wrongQuestionIds, ['parking2']);
  });

  test('T9 invalid: a practice quiz with no mistakes is rejected', () {
    expect(
      () => service.startPracticeQuiz(makeQuestions('speed', 2), []),
      throwsStateError,
    );
  });

  test('T10 invalid: a practice quiz whose mistakes are not in the content is rejected', () {
    expect(
      () => service.startPracticeQuiz(makeQuestions('speed', 2), ['missing']),
      throwsArgumentError,
    );
  });

  test('T43 invalid: calling addAnswer on the quiz after the last question is rejected', () {
    final quiz = Quiz([makeQuestion('speed1')]);
    quiz.addAnswer(0);

    expect(() => quiz.addAnswer(0), throwsStateError);
    expect(quiz.isFinished, isTrue);
  });

  test('T47 normal: a topic quiz holds only the questions of that topic', () {
    final all = [...makeQuestions('speed', 2), ...makeQuestions('parking', 2)];
    final quiz = service.startTopicQuiz('speed', all);

    expect(quiz.questions.map((q) => q.id), ['speed1', 'speed2']);
  });

  test('T48 boundary: an all-wrong quiz scores 0 and lists every question as wrong', () {
    final quiz = service.startTopicQuiz('speed', makeQuestions('speed', 2));
    service.answer(quiz, 1);
    service.answer(quiz, 1);
    final result = service.finish(quiz)!.single;

    expect(result.score, 0);
    expect(result.percent, 0);
    expect(result.wrongQuestionIds, ['speed1', 'speed2']);
  });

  test('T49 boundary: a question needs 2 to 4 options', () {
    expect(() => makeQuestion('q1', options: const ['A']), throwsArgumentError);
    expect(
      () => makeQuestion('q1', options: const ['A', 'B', 'C', 'D', 'E']),
      throwsArgumentError,
    );
    expect(makeQuestion('q1', options: const ['A', 'B']).options, hasLength(2));
    expect(makeQuestion('q1', options: const ['A', 'B', 'C', 'D']).options, hasLength(4));
  });

  test('T50 boundary: correctIndex must point to one of the options', () {
    expect(() => makeQuestion('q1', correctIndex: -1), throwsArgumentError);
    expect(() => makeQuestion('q1', correctIndex: 3), throwsArgumentError);
    expect(makeQuestion('q1', correctIndex: 2).correctIndex, 2);
  });

  test('T51 boundary: an answer of -1 is rejected, and the last option is accepted', () {
    final quiz = service.startTopicQuiz('speed', makeQuestions('speed', 1));

    expect(() => service.answer(quiz, -1), throwsRangeError);
    service.answer(quiz, 2);
    expect(quiz.answers, [2]);
  });

  test('T52 special case: a practice quiz skips mistakes that are no longer in the content', () {
    final quiz = service.startPracticeQuiz(makeQuestions('speed', 2), ['speed2', 'removed']);

    expect(quiz.questions.map((q) => q.id), ['speed2']);
  });
}
