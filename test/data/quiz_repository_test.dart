import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/data/quiz_repository.dart';
import 'package:traffic_law/service/user_progress_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loadQuiz loads the 10 questions from the asset', () async {
    final quiz = await QuizRepository().loadQuiz();

    expect(quiz.id, 'quiz-law-batch1');
    expect(quiz.questions.length, 10);
    expect(() => UserProgressService().validateQuiz(quiz), returnsNormally);
  });
}
