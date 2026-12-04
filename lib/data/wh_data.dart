import 'dart:math';
import 'package:flutter/material.dart';
import '../models/wh_models.dart';
import '../theme/app_theme.dart';

class WhData {
  static final List<WhWordInfo> words = [
    WhWordInfo(
      word: 'What',
      meaning: 'Apa',
      description: 'Menanyakan benda, hal, informasi, atau kegiatan.',
      example: 'What is your name?',
      icon: Icons.lightbulb_rounded,
      color: AppTheme.whColors['What']!,
    ),
    WhWordInfo(
      word: 'Where',
      meaning: 'Di mana / Ke mana',
      description: 'Menanyakan tempat, lokasi, atau arah tujuan.',
      example: 'Where do you live?',
      icon: Icons.location_on_rounded,
      color: AppTheme.whColors['Where']!,
    ),
    WhWordInfo(
      word: 'When',
      meaning: 'Kapan',
      description: 'Menanyakan waktu, hari, tanggal, atau momen.',
      example: 'When does the class start?',
      icon: Icons.access_time_filled_rounded,
      color: AppTheme.whColors['When']!,
    ),
    WhWordInfo(
      word: 'Who',
      meaning: 'Siapa',
      description: 'Menanyakan orang atau pelaku (subjek/objek).',
      example: 'Who is your English teacher?',
      icon: Icons.person_rounded,
      color: AppTheme.whColors['Who']!,
    ),
    WhWordInfo(
      word: 'Why',
      meaning: 'Mengapa / Kenapa',
      description: 'Menanyakan alasan atau sebab terjadinya sesuatu.',
      example: 'Why are you late today?',
      icon: Icons.psychology_rounded,
      color: AppTheme.whColors['Why']!,
    ),
    WhWordInfo(
      word: 'Which',
      meaning: 'Yang mana',
      description: 'Menanyakan pilihan di antara beberapa opsi terbatas.',
      example: 'Which color do you prefer, blue or red?',
      icon: Icons.fact_check_rounded,
      color: AppTheme.whColors['Which']!,
    ),
    WhWordInfo(
      word: 'Whose',
      meaning: 'Milik siapa',
      description: 'Menanyakan kepemilikan suatu benda.',
      example: 'Whose bag is on the table?',
      icon: Icons.vpn_key_rounded,
      color: AppTheme.whColors['Whose']!,
    ),
    WhWordInfo(
      word: 'How',
      meaning: 'Bagaimana / Berapa',
      description:
          'Menanyakan cara, kondisi, umur (How old), atau jumlah (How many/much).',
      example: 'How old are you?',
      icon: Icons.build_rounded,
      color: AppTheme.whColors['How']!,
    ),
  ];

  static WhWordInfo getInfoByWord(String word) {
    return words.firstWhere(
      (w) => w.word.toLowerCase() == word.toLowerCase(),
      orElse: () => words.first,
    );
  }

  /// Bank soal lengkap (masing-masing WH-word punya 2 variasi soal)
  static const List<QuizQuestion> questionPool = [
    // WHAT
    QuizQuestion(
      answerText: 'I am reading a book about Flutter.',
      questionTail: 'are you reading right now?',
      correctWord: 'What',
      options: ['Where', 'Who', 'What', 'How'],
    ),
    QuizQuestion(
      answerText: 'My favorite hobby is playing basketball.',
      questionTail: 'is your favorite hobby?',
      correctWord: 'What',
      options: ['What', 'Which', 'Whose', 'When'],
    ),

    // WHERE
    QuizQuestion(
      answerText: 'I live in Bangka Belitung.',
      questionTail: 'do you live?',
      correctWord: 'Where',
      options: ['What', 'Where', 'When', 'Who'],
    ),
    QuizQuestion(
      answerText: 'They are studying in the campus library.',
      questionTail: 'are they studying?',
      correctWord: 'Where',
      options: ['Why', 'Where', 'How', 'Which'],
    ),

    // WHEN
    QuizQuestion(
      answerText: 'The meeting starts at 9 AM.',
      questionTail: 'does the meeting start?',
      correctWord: 'When',
      options: ['When', 'Where', 'How', 'Why'],
    ),
    QuizQuestion(
      answerText: 'We will visit the museum next Sunday.',
      questionTail: 'will you visit the museum?',
      correctWord: 'When',
      options: ['Where', 'What', 'Whose', 'When'],
    ),

    // WHO
    QuizQuestion(
      answerText: 'Mr. Budi is our software engineering lecturer.',
      questionTail: 'is your software engineering lecturer?',
      correctWord: 'Who',
      options: ['Whose', 'How', 'Who', 'Where'],
    ),
    QuizQuestion(
      answerText: 'Sarah won the photography competition yesterday.',
      questionTail: 'won the photography competition yesterday?',
      correctWord: 'Who',
      options: ['Who', 'What', 'Which', 'Why'],
    ),

    // WHY
    QuizQuestion(
      answerText: 'Because I missed the morning bus.',
      questionTail: 'did you arrive late?',
      correctWord: 'Why',
      options: ['What', 'Why', 'Which', 'Who'],
    ),
    QuizQuestion(
      answerText: 'Because she wants to become a software engineer.',
      questionTail: 'is she learning coding every day?',
      correctWord: 'Why',
      options: ['How', 'When', 'Why', 'Where'],
    ),

    // WHICH
    QuizQuestion(
      answerText: 'I prefer the black jacket over the white one.',
      questionTail: 'jacket do you prefer?',
      correctWord: 'Which',
      options: ['Which', 'What', 'When', 'Why'],
    ),
    QuizQuestion(
      answerText: 'The second bus goes directly to the city center.',
      questionTail: 'bus goes to the city center?',
      correctWord: 'Which',
      options: ['Where', 'Whose', 'Which', 'Who'],
    ),

    // WHOSE
    QuizQuestion(
      answerText: 'That red laptop belongs to Rina.',
      questionTail: 'laptop is that?',
      correctWord: 'Whose',
      options: ['Who', 'Which', 'Whose', 'What'],
    ),
    QuizQuestion(
      answerText: 'It is my brother’s motorcycle parked outside.',
      questionTail: 'motorcycle is parked outside?',
      correctWord: 'Whose',
      options: ['Whose', 'Who', 'How', 'Which'],
    ),

    // HOW
    QuizQuestion(
      answerText: 'I am 14 years old.',
      questionTail: 'old are you?',
      correctWord: 'How',
      options: ['Whose', 'Where', 'How', 'Why'],
    ),
    QuizQuestion(
      answerText: 'She goes to campus by motorcycle.',
      questionTail: 'does she go to campus?',
      correctWord: 'How',
      options: ['Why', 'How', 'When', 'Which'],
    ),
  ];

  /// Menghasilkan tepat 10 soal dengan jaminan ke-8 kata tanya
  /// masing-masing muncul minimal 1 kali sebagai jawaban benar.
  static List<QuizQuestion> generateBalancedQuestions({int totalCount = 10}) {
    final random = Random();
    final List<QuizQuestion> selectedQuestions = [];
    final List<QuizQuestion> remainingPool = [];

    // 1. Ambil 1 soal wajib untuk masing-masing dari 8 kata tanya
    for (final wh in words) {
      final matching = questionPool
          .where((q) => q.correctWord.toLowerCase() == wh.word.toLowerCase())
          .toList()
        ..shuffle(random);

      if (matching.isNotEmpty) {
        selectedQuestions.add(matching.first);
        if (matching.length > 1) {
          remainingPool.addAll(matching.sublist(1));
        }
      }
    }

    // 2. Ambil 2 soal tambahan secara acak dari sisa soal agar genap 10 soal
    remainingPool.shuffle(random);
    final int extraNeeded = totalCount - selectedQuestions.length;
    if (extraNeeded > 0) {
      selectedQuestions.addAll(remainingPool.take(extraNeeded));
    }

    // 3. Acak urutan ke-10 soal dan acak juga urutan 4 opsi jawabannya
    selectedQuestions.shuffle(random);
    return selectedQuestions.map((q) {
      final shuffledOptions = List<String>.from(q.options)..shuffle(random);
      return QuizQuestion(
        answerText: q.answerText,
        questionTail: q.questionTail,
        correctWord: q.correctWord,
        options: shuffledOptions,
      );
    }).toList();
  }
}