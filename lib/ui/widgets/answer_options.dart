import 'package:flutter/material.dart';

import '../../model/quiz/question.dart';
import 'answer_option_tile.dart';
import 'image_answer_tile.dart';

// The options of a question: rows of 2 pictures when any option has an image,
// otherwise a list of text tiles. onOptionTap null = not tappable.
class AnswerOptions extends StatelessWidget {
  const AnswerOptions({
    super.key,
    required this.options,
    required this.stateOf,
    required this.onOptionTap,
  });

  final List<AnswerOption> options;
  final AnswerState Function(AnswerOption option) stateOf;
  final ValueChanged<String>? onOptionTap;

  @override
  Widget build(BuildContext context) {
    bool hasImages = false;
    for (final option in options) {
      if (option.imagePath != null) hasImages = true;
    }

    final tap = onOptionTap;
    List<Widget> tiles = [];
    for (final option in options) {
      final VoidCallback? onTap = tap == null ? null : () => tap(option.id);
      final imagePath = option.imagePath;
      if (imagePath != null) {
        tiles.add(
          ImageAnswerTile(
            imagePath: imagePath,
            label: 'Picture ${tiles.length + 1}',
            state: stateOf(option),
            onTap: onTap,
          ),
        );
      } else {
        tiles.add(
          AnswerOptionTile(
            text: option.text,
            state: stateOf(option),
            onTap: onTap,
          ),
        );
      }
    }

    if (!hasImages) {
      return Column(children: tiles);
    }

    // Rows of 2 pictures. An odd last picture gets an empty place next to it.
    List<Widget> rows = [];
    for (int i = 0; i < tiles.length; i += 2) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12), // same gap as text tiles
          child: Row(
            children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: 12),
              Expanded(
                child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}
