import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/data/certificate_store.dart';
import 'package:traffic_law/data/progress_store.dart';
import 'package:traffic_law/model/achievement/certificate.dart';

import '../support/fake_preferences.dart';
import '../support/fixtures.dart';

void main() {
  final certificate = Certificate(holderName: 'Sok', issuedAt: submittedAt);
  late FakePreferences preferences;
  late CertificateStore store;

  setUp(() {
    preferences = FakePreferences();
    store = CertificateStore(preferences: preferences);
  });

  test('nothing saved yet gives no certificate', () async {
    expect(await store.load(), isNull);
  });

  test('a new store reads what was saved', () async {
    await store.save(certificate);

    final loaded = await CertificateStore(preferences: preferences).load();
    expect(loaded?.holderName, 'Sok');
    expect(loaded?.issuedAt, submittedAt);
  });

  test(
    'the certificate and the progress do not overwrite each other',
    () async {
      final progress = ProgressStore(preferences: preferences);
      await store.save(certificate);
      await progress.save([done('p1')]);

      expect((await store.load())?.holderName, 'Sok');
      expect(await progress.load(), hasLength(1));
    },
  );

  final unreadable = {
    'no json': 'oops',
    'not an object': '[]',
    'another version': '{"version": 99, "certificate": {}}',
    'no certificate': '{"version": 1}',
    'no name':
        '{"version": 1, "certificate": {"issuedAt": "2026-12-27T10:00:00"}}',
    'a wrong date':
        '{"version": 1, "certificate": {"holderName": "Sok", "issuedAt": "x"}}',
  };
  for (final MapEntry(key: name, value: text) in unreadable.entries) {
    test('unreadable data gives no certificate: $name', () async {
      await store.save(certificate);
      preferences.values.updateAll((_, _) => text);

      expect(await store.load(), isNull);
    });
  }

  test('a phone that cannot read gives no certificate', () async {
    final store = CertificateStore(preferences: FakePreferences(broken: true));
    expect(await store.load(), isNull);
  });

  test('a failed save is reported to the caller', () {
    final store = CertificateStore(preferences: FakePreferences(broken: true));
    expect(store.save(certificate), throwsStateError);
  });
}
