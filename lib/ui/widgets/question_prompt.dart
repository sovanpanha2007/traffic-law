import 'package:flutter/material.dart';

import '../../model/quiz/question.dart';
import 'asset_image_box.dart';

// The question text, with its image above when it has one.
class QuestionPrompt extends StatelessWidget {
  const QuestionPrompt({super.key, required this.question});

  final Question question;

  @override
  Widget build(BuildContext context) {
    final imagePath = question.imagePath;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (imagePath != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Center(child: AssetImageBox(path: imagePath, height: 180)),
          ),
        Text(question.text, style: const TextStyle(fontSize: 18)),
      ],
    );
  }
}
