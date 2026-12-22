abstract class ContentBlock {
  const ContentBlock();

  factory ContentBlock.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    switch (type) {
      case 'text':
        return TextBlock.fromJson(json);
      case 'image':
        return ImageBlock.fromJson(json);
      default:
        throw ArgumentError('Unknown block type: $type');
    }
  }
}

class TextBlock extends ContentBlock {
  final String text;

  const TextBlock({required this.text});

  factory TextBlock.fromJson(Map<String, dynamic> json) {
    return TextBlock(text: json['text'] as String);
  }
}

class ImageBlock extends ContentBlock {
  final String imagePath;
  final String? caption;

  const ImageBlock({required this.imagePath, this.caption});

  factory ImageBlock.fromJson(Map<String, dynamic> json) {
    return ImageBlock(
      imagePath: json['imagePath'] as String,
      caption: json['caption'] as String?,
    );
  }
}

class LessonContent {
  final List<ContentBlock> blocks;

  const LessonContent({required this.blocks});

  factory LessonContent.fromJson(Map<String, dynamic> json) {
    final blocksJson = json['blocks'] as List<dynamic>;
    return LessonContent(
      blocks: blocksJson
          .map((b) => ContentBlock.fromJson(b as Map<String, dynamic>))
          .toList(),
    );
  }
}
