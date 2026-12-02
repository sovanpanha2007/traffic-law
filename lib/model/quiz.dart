import 'question.dart';

class Quiz {
  final List<Question> questions;
  final List<int> _answers = [];

  Quiz({required this.questions});
}