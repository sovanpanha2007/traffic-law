import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traffic_law/data/progress_store.dart';

import '../support/fixtures.dart';

// Keeps the values in memory instead of on a phone.
class FakePreferences extends Fake implements SharedPreferencesAsync {
  FakePreferences({this.broken = false});

  final values = <String, String>{};
  final bool broken;

  @override
  Future<String?> getString(String key) async {
    if (broken) throw StateError('cannot read');
    return values[key];
  }

  @override
  Future<void> setString(String key, String value) async {
    if (broken) throw StateError('cannot write');
    values[key] = value;
  }
}

void main() {
  late FakePreferences preferences;
  late ProgressStore store;

  setUp(() {
    preferences = FakePreferences();
    store = ProgressStore(preferences: preferences);
  });

  test('nothing saved yet gives empty progress', () async {
    expect(await store.load(), isEmpty);
  });

  test('a new store reads what was saved', () async {
    await store.save([done('p1'), done('p2')]);

    final loaded = await ProgressStore(preferences: preferences).load();
    expect(loaded.map((p) => (p.pointId, p.completedAt)), [
      ('p1', completedAt),
      ('p2', completedAt),
    ]);
  });

  test('saving again replaces the old list', () async {
    await store.save([done('p1')]);
    await store.save([done('p1'), done('p2')]);

    expect((await store.load()).map((p) => p.pointId), ['p1', 'p2']);
  });

  final unreadable = {
    'no json': 'oops',
    'not an object': '[]',
    'another version': '{"version": 99, "progress": []}',
    'no progress': '{"version": 1}',
    'a point without an id': '{"version": 1, "progress": [{}]}',
    'a wrong date':
        '{"version": 1, "progress": [{"pointId": "p1", "completedAt": "x"}]}',
  };
  for (final MapEntry(key: name, value: text) in unreadable.entries) {
    test('unreadable data gives empty progress: $name', () async {
      await store.save([done('p1')]);
      preferences.values.updateAll((_, _) => text);

      expect(await store.load(), isEmpty);
    });
  }

  test('a phone that cannot read gives empty progress', () async {
    final store = ProgressStore(preferences: FakePreferences(broken: true));
    expect(await store.load(), isEmpty);
  });

  test('a failed save is reported to the caller', () {
    final store = ProgressStore(preferences: FakePreferences(broken: true));
    expect(store.save([done('p1')]), throwsStateError);
  });
}
