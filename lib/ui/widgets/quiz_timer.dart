import 'package:flutter/material.dart';

class QuizTimer extends StatelessWidget {
  const QuizTimer({super.key, required this.secondsLeft});

  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final minutes = (secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (secondsLeft % 60).toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            '$minutes:$seconds',
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
