import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/data/progress_store.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';

// Remembers what was saved instead of writing it on a phone.
class FakeProgressStore extends Fake implements ProgressStore {
  bool broken = false;
  List<LearningProgress> saved = const [];

  @override
  Future<void> save(List<LearningProgress> progress) async {
    if (broken) throw StateError('cannot write');
    saved = progress;
  }
}
