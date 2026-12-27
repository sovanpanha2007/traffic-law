import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/data/attempt_store.dart';

import '../support/fake_preferences.dart';
import '../support/fixtures.dart';

void main() {
  late FakePreferences preferences;
  late AttemptStore store;
  final quiz = buildQuiz();
  final attempts = {
    'quiz_1': [
      answerAll(quiz, correct: 1),
      answerAll(quiz, correct: 4, attemptId: 'attempt_2'),
    ],
  };

  setUp(() {
    preferences = FakePreferences();
    store = AttemptStore(preferences: preferences);
  });

  test('nothing saved yet gives no attempts', () async {
    expect(await store.load(), isEmpty);
  });

  test('a new store reads what was saved', () async {
    await store.save(attempts);

    final loaded = await AttemptStore(preferences: preferences).load();
    expect(loaded.keys, ['quiz_1']);
    final [first, second] = loaded['quiz_1']!;
    expect(first.id, 'attempt_1');
    expect(first.startedAt, startedAt);
    expect(first.submittedAt, submittedAt);
    expect(first.answers.map((a) => (a.questionId, a.selectedOptionId)), [
      ('q1', 'a'),
      ('q2', 'b'),
      ('q3', 'b'),
      ('q4', 'b'),
    ]);
    expect(first.correctCount, 1);
    expect(second.id, 'attempt_2');
    expect(quiz.isPassedBy(second), isTrue);
  });

  final unreadable = {
    'no json': 'oops',
    'another version': '{"version": 99, "attempts": {}}',
    'no attempts': '{"version": 1}',
    'an empty attempt': '{"version": 1, "attempts": {"quiz_1": [{}]}}',
  };
  for (final MapEntry(key: name, value: text) in unreadable.entries) {
    test('unreadable data gives no attempts: $name', () async {
      await store.save(attempts);
      preferences.values.updateAll((_, _) => text);

      expect(await store.load(), isEmpty);
    });
  }

  test('a phone that cannot read gives no attempts', () async {
    final store = AttemptStore(preferences: FakePreferences(broken: true));
    expect(await store.load(), isEmpty);
  });

  test('a failed save is reported to the caller', () {
    final store = AttemptStore(preferences: FakePreferences(broken: true));
    expect(store.save(attempts), throwsStateError);
  });
}
