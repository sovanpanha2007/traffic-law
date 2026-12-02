abstract class Lesson {
  final int id;
  const Lesson({required this.id});
}

class SignLesson extends Lesson {
  final String imgPath;
  final String content;

  const SignLesson({required super.id, required this.imgPath, required this.content});
}

class LawLesson extends Lesson {
  final String question;
  final String answer;

  const LawLesson({required super.id, required this.question, required this.answer});
}