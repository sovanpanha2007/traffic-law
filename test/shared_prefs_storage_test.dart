import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traffic_law/data/progress_storage.dart';
import 'package:traffic_law/model/quiz_result.dart';

import 'test_data.dart';

void main() {
  test('T33 normal: results and mistakes survive a save and load on the phone storage', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = SharedPrefsProgressStorage();
    final date = DateTime(2026, 11, 20, 9, 15);

    await storage.saveResult(QuizResult(
      topicId: 'speed',
      score: 1,
      total: 2,
      wrongQuestionIds: const ['sp02'],
      correctQuestionIds: const ['sp01'],
      date: date,
    ));
    await storage.saveMistakeIds(['sp02']);

    final results = await storage.loadResults();
    expect(results.single.topicId, 'speed');
    expect(results.single.date, date);
    expect(await storage.loadMistakeIds(), ['sp02']);
  });

  test('T34 normal: reset removes all saved progress from the phone storage', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = SharedPrefsProgressStorage();
    await storage.saveMistakeIds(['sp02']);

    await storage.resetAll();

    expect(await storage.loadMistakeIds(), isEmpty);
    expect(await storage.loadResults(), isEmpty);
  });

  test('T66 normal: every saved result is kept, with all its fields', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = SharedPrefsProgressStorage();
    final first = DateTime(2026, 11, 20);
    final second = DateTime(2026, 11, 21);
    await storage.saveResult(
      makeResult('speed', correct: const ['sp01'], wrong: const ['sp02'], date: first),
    );
    await storage.saveResult(makeResult('parking', wrong: const ['pk01'], date: second));

    final results = await storage.loadResults();

    expect(results.map((r) => r.topicId), ['speed', 'parking']);
    expect(results[0].score, 1);
    expect(results[0].total, 2);
    expect(results[0].correctQuestionIds, ['sp01']);
    expect(results[0].wrongQuestionIds, ['sp02']);
    expect(results[0].date, first);
    expect(results[1].score, 0);
    expect(results[1].total, 1);
    expect(results[1].correctQuestionIds, isEmpty);
    expect(results[1].wrongQuestionIds, ['pk01']);
    expect(results[1].date, second);
  });

  test('T67 normal: reset removes saved results too', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = SharedPrefsProgressStorage();
    await storage.saveResult(makeResult('speed', wrong: const ['sp02']));

    await storage.resetAll();

    expect(await storage.loadResults(), isEmpty);
  });
}
