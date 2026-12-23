// One flashcard of a lesson; `article` is the law reference, e.g. "Article 5".
class LessonCard {
  final String id;
  final String title;
  final String body;
  final String? imagePath;
  final String article;

  const LessonCard({
    required this.id,
    required this.title,
    required this.body,
    this.imagePath,
    required this.article,
  });

  factory LessonCard.fromJson(Map<String, dynamic> json) {
    return LessonCard(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      imagePath: json['imagePath'] as String?,
      article: json['article'] as String,
    );
  }
}
