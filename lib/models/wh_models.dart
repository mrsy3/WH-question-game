import 'package:flutter/material.dart';

class WhWordInfo {
  final String word;
  final String meaning;
  final String description;
  final String example;
  final IconData icon;
  final Color color;

  const WhWordInfo({
    required this.word,
    required this.meaning,
    required this.description,
    required this.example,
    required this.icon,
    required this.color,
  });
}

class QuizQuestion {
  final String answerText;
  final String questionTail; // Bagian kalimat setelah kata tanya
  final String correctWord;
  final List<String> options;

  const QuizQuestion({
    required this.answerText,
    required this.questionTail,
    required this.correctWord,
    required this.options,
  });
}