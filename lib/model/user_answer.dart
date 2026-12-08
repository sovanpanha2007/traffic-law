class UserAnswer {
  final String questionId;
  final String selectedOptionId;
  final bool isCorrect;

  const UserAnswer({
    required this.questionId,
    required this.selectedOptionId,
    required this.isCorrect,
  });
}
