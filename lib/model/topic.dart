import 'package:traffic_law/model/lesson.dart';

abstract class Topic {
  final int id;
  final String title;

  const Topic({required this.id, required this.title});
}

class SignTopic extends Topic {
  final List<SignLesson> lessons;

  const SignTopic({
    required super.id,
    required super.title,
    required this.lessons,
  });
}

class LawTopic extends Topic {
  final List<LawLesson> lessons;

  const LawTopic({
    required super.id,
    required super.title,
    required this.lessons,
  });
}

class PdfTopic extends Topic {
  final String pdfPath;

  const PdfTopic({
    required super.id,
    required super.title,
    required this.pdfPath,
  });
}
