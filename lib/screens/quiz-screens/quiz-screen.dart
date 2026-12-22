import 'package:flutter/material.dart';

class QuizScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Quiz Screen'),
      ),
    );
  }
}