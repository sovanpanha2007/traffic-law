class Question {
  final String question;
  final List<Map<int, String>> options;
  final int correctIndex;

  Question({
    required this.question,
    required this.options,
    required this.correctIndex,
  });

}