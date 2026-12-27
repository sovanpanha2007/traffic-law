import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/data/attempt_store.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';

// Remembers what was saved instead of writing it on a phone.
class FakeAttemptStore extends Fake implements AttemptStore {
  bool broken = false;
  Map<String, List<QuizAttempt>> saved = const {};

  @override
  Future<void> save(Map<String, List<QuizAttempt>> attempts) async {
    if (broken) throw StateError('cannot write');
    saved = attempts;
  }
}
