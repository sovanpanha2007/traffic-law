import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw = File('assets/data/law.json').readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;
  final chapters = data['chapters'] as List<dynamic>;
  final articles = [
    for (final c in chapters)
      ...(c as Map<String, dynamic>)['articles'] as List<dynamic>,
  ];

  test('law.json has 12 chapters', () {
    expect(chapters.length, 12);
  });

  test('law.json has articles 1..92 in order with no gaps', () {
    final numbers = [
      for (final a in articles) (a as Map<String, dynamic>)['number'],
    ];
    expect(numbers, List<int>.generate(92, (i) => i + 1));
  });

  test('law.json contains no Khmer characters', () {
    expect(RegExp(r'[\u1780-\u17FF]').hasMatch(raw), isFalse);
  });
}
