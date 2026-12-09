abstract class ContentBlock {
  const ContentBlock();
}

class TextBlock extends ContentBlock {
  final String text;

  const TextBlock({required this.text});
}

class ImageBlock extends ContentBlock {
  final String imagePath;
  final String? caption;

  const ImageBlock({required this.imagePath, this.caption});
}

class LessonContent {
  final List<ContentBlock> blocks;

  const LessonContent({required this.blocks});
}
