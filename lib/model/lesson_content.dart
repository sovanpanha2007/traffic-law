import 'package:traffic_law/model/localized_text.dart';

abstract class ContentBlock {
  const ContentBlock();
}

class TextBlock extends ContentBlock {
  final LocalizedText text;

  const TextBlock({required this.text});
}

class ImageBlock extends ContentBlock {
  final String imagePath;
  final LocalizedText? caption;

  const ImageBlock({required this.imagePath, this.caption});
}

class LessonContent {
  final List<ContentBlock> blocks;

  const LessonContent({required this.blocks});
}
