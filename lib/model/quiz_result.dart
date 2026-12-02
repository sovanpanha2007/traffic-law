class QuizResult {
  final int id;
  final int score;
  final int totalQuestions; 
  final DateTime date; 

  const QuizResult({
    required this.id,
    required this.score,
    required this.totalQuestions,
    required this.date,
  });
}
