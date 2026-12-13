import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/sound_helper.dart';
import '../widgets/animated_helpers.dart';
import '../widgets/chunky_button.dart';
import 'game_screen.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final int correctCount;
  final int totalQuestions;
  final int bestScore;
  final bool isOutOfLives;

  const ResultScreen({
    super.key,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    required this.bestScore,
    required this.isOutOfLives,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _cardScale;
  late final Animation<double> _star1Scale;
  late final Animation<double> _star2Scale;
  late final Animation<double> _star3Scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _cardScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
    );
    _star1Scale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.30, 0.65, curve: Curves.elasticOut),
    );
    _star2Scale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 0.82, curve: Curves.elasticOut),
    );
    _star3Scale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.60, 1.0, curve: Curves.elasticOut),
    );

    _controller.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!widget.isOutOfLives && widget.correctCount > 0) {
        SoundHelper.playVictory();
      } else {
        SoundHelper.playLost();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _calculateStars() {
    if (widget.correctCount == 0) return 0;
    final double ratio = widget.correctCount / widget.totalQuestions;
    if (ratio >= 0.85) return 3;
    if (ratio >= 0.5) return 2;
    return 1;
  }

  String _getHeadline(int stars) {
    if (widget.isOutOfLives) return 'Nyawa habis, coba lagi!';
    if (stars == 3) return 'Luar biasa, Master WH!';
    if (stars == 2) return 'Kerja bagus, terus latih!';
    return 'Lumayan, yuk coba lagi!';
  }

  @override
  Widget build(BuildContext context) {
    final int stars = _calculateStars();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.mainBackgroundGradient,
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: ScaleTransition(
                scale: _cardScale,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 3 Bintang muncul berurutan dengan efek membal
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          ScaleTransition(
                            scale: _star1Scale,
                            child: _buildStar(filled: stars >= 1, size: 46),
                          ),
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: ScaleTransition(
                              scale: _star2Scale,
                              child: _buildStar(filled: stars >= 2, size: 58),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ScaleTransition(
                            scale: _star3Scale,
                            child: _buildStar(filled: stars >= 3, size: 46),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _getHeadline(stars),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Angka skor berputar naik dari 0 ke skor akhir
                      TweenAnimationBuilder<int>(
                        tween: IntTween(begin: 0, end: widget.score),
                        duration: const Duration(milliseconds: 1100),
                        curve: Curves.easeOutCubic,
                        builder: (_, val, __) => Text(
                          '$val',
                          style: const TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.primaryMid,
                            height: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'TOTAL SKOR',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textMuted,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    '${widget.correctCount} / ${widget.totalQuestions}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Soal Benar',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 32,
                              color: Colors.grey.shade300,
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    '${widget.bestScore}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFF59E0B),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Skor Terbaik',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      ChunkyButton(
                        color: AppTheme.primaryMid,
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            SmoothPageRoute(
                              page: GameScreen(bestScore: widget.bestScore),
                            ),
                          );
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.refresh_rounded,
                                color: Colors.white, size: 22),
                            SizedBox(width: 8),
                            Text(
                              'Main Lagi',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {
                          SoundHelper.playClick();
                          // Start the menu intro from the tap itself, then
                          // return immediately. HomeScreen also requests it
                          // on route return; the music queue deduplicates it.
                          SoundHelper.playIntro();
                          Navigator.pop(context, widget.bestScore);
                        },
                        child: const Text(
                          'Kembali ke menu',
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStar({required bool filled, required double size}) {
    return Icon(
      filled ? Icons.star_rounded : Icons.star_outline_rounded,
      color: const Color(0xFFFFB703),
      size: size,
    );
  }
}
