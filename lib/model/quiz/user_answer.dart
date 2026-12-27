class UserAnswer {
  final String questionId;
  final String selectedOptionId;
  final bool isCorrect;

  const UserAnswer({
    required this.questionId,
    required this.selectedOptionId,
    required this.isCorrect, // snapshot easily to acess without looking up the quiz
  });

  factory UserAnswer.fromJson(Map<String, dynamic> json) {
    return UserAnswer(
      questionId: json['questionId'] as String,
      selectedOptionId: json['selectedOptionId'] as String,
      isCorrect: json['isCorrect'] as bool,
    );
  }

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'selectedOptionId': selectedOptionId,
    'isCorrect': isCorrect,
  };
}
