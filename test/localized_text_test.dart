import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/localized_text.dart';

void main() {
  test('returns the text of the chosen language', () {
    const text = LocalizedText(km: 'ផ្លូវ', en: 'Road');

    expect(text.of(AppLanguage.km), 'ផ្លូវ');
    expect(text.of(AppLanguage.en), 'Road');
  });

  test('falls back to Khmer when English is missing', () {
    const text = LocalizedText(km: 'ផ្លូវ');

    expect(text.of(AppLanguage.en), 'ផ្លូវ');
  });

  test('falls back to English when Khmer is missing', () {
    const text = LocalizedText(en: 'Road');

    expect(text.of(AppLanguage.km), 'Road');
  });

  test('rejects a text with no language', () {
    expect(() => LocalizedText(), throwsA(isA<AssertionError>()));
  });
}
