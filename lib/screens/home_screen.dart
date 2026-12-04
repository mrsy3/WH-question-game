import 'package:flutter/material.dart';
import '../data/score_storage.dart';
import '../data/wh_data.dart';
import '../theme/app_theme.dart';
import '../utils/sound_helper.dart';
import '../widgets/animated_helpers.dart';
import '../widgets/chunky_button.dart';
import '../widgets/wh_detail_sheet.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _bestScore = 0;
  late final AnimationController _entranceController;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;

  @override
  void initState() {
    super.initState();
    _loadBestScore();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    _headerFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
    ));

    _cardFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.25, 1.0, curve: Curves.easeOut),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
    ));

    _entranceController.forward();
  }

  Future<void> _loadBestScore() async {
    final savedScore = await ScoreStorage.getBestScore();
    if (mounted) {
      setState(() => _bestScore = savedScore);
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _startGame() async {
    final int? returnedScore = await Navigator.push<int>(
      context,
      SmoothPageRoute(page: GameScreen(bestScore: _bestScore)),
    );

    if (returnedScore != null) {
      await ScoreStorage.saveBestScore(returnedScore);
    }
    await _loadBestScore();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.mainBackgroundGradient,
        ),
        child: Stack(
          children: [
            // Dekorasi lingkaran melayang
            Positioned(
              top: -60,
              right: -40,
              child: FloatingWidget(
                distance: 10,
                duration: const Duration(milliseconds: 3200),
                child: CircleAvatar(
                  radius: 120,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -50,
              child: FloatingWidget(
                distance: -12,
                duration: const Duration(milliseconds: 3800),
                child: CircleAvatar(
                  radius: 140,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 28)
                            .clamp(0, double.infinity),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // 1. Badge Skor Terbaik
                          Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.emoji_events_rounded,
                                      color: Colors.amber, size: 18),
                                  const SizedBox(width: 6),
                                  TweenAnimationBuilder<int>(
                                    tween: IntTween(begin: 0, end: _bestScore),
                                    duration: const Duration(milliseconds: 600),
                                    builder: (_, val, __) => Text(
                                      'Skor Terbaik: $val',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // 2. Header Logo + Judul
                          FadeTransition(
                            opacity: _headerFade,
                            child: SlideTransition(
                              position: _headerSlide,
                              child: Column(
                                children: [
                                  FloatingWidget(
                                    distance: 6,
                                    child: Container(
                                      width: 76,
                                      height: 76,
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.18),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.35),
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.12),
                                            blurRadius: 16,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: const Center(
                                        child: Text(
                                          '?',
                                          style: TextStyle(
                                            fontSize: 42,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'WH-Quest',
                                    style: TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Game seru belajar kata tanya bahasa Inggris',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color:
                                          Colors.white.withValues(alpha: 0.88),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // 3. Card Utama
                          FadeTransition(
                            opacity: _cardFade,
                            child: SlideTransition(
                              position: _cardSlide,
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.18),
                                      blurRadius: 24,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    const Text(
                                      'Kenali dulu 8 kata tanya',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Ketuk kartu untuk melihat fungsi & contoh',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textMuted,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    _buildWordGrid(),
                                    const SizedBox(height: 20),
                                    ChunkyButton(
                                      color: AppTheme.primaryMid,
                                      onPressed: _startGame,
                                      child: const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.play_arrow_rounded,
                                              color: Colors.white, size: 26),
                                          SizedBox(width: 8),
                                          Text(
                                            'Mulai Main',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWordGrid() {
    final words = WhData.words;
    return Column(
      children: List.generate((words.length / 2).ceil(), (rowIndex) {
        final int firstIdx = rowIndex * 2;
        final int secondIdx = firstIdx + 1;
        final firstItem = words[firstIdx];
        final secondItem = secondIdx < words.length ? words[secondIdx] : null;

        return Padding(
          padding: EdgeInsets.only(bottom: rowIndex < 3 ? 10 : 0),
          child: Row(
            children: [
              Expanded(
                child: _AnimatedWhTile(
                  index: firstIdx,
                  word: firstItem.word,
                  icon: firstItem.icon,
                  color: firstItem.color,
                  onTapWithPosition: (globalPos) {
                    SoundHelper.playSparkle();
                    SparkleBurstOverlay.show(
                        context, globalPos, firstItem.color);
                    WhDetailSheet.show(context, firstItem);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: secondItem != null
                    ? _AnimatedWhTile(
                        index: secondIdx,
                        word: secondItem.word,
                        icon: secondItem.icon,
                        color: secondItem.color,
                        onTapWithPosition: (globalPos) {
                          SoundHelper.playSparkle();
                          SparkleBurstOverlay.show(
                              context, globalPos, secondItem.color);
                          WhDetailSheet.show(context, secondItem);
                        },
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _AnimatedWhTile extends StatefulWidget {
  final int index;
  final String word;
  final IconData icon;
  final Color color;
  final ValueChanged<Offset> onTapWithPosition;

  const _AnimatedWhTile({
    required this.index,
    required this.word,
    required this.icon,
    required this.color,
    required this.onTapWithPosition,
  });

  @override
  State<_AnimatedWhTile> createState() => _AnimatedWhTileState();
}

class _AnimatedWhTileState extends State<_AnimatedWhTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 350 + (widget.index * 60)),
      curve: Curves.easeOutBack,
      builder: (_, val, child) => Transform.scale(
        scale: val.clamp(0.0, 1.15),
        child: child,
      ),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (details) {
          setState(() => _pressed = false);
          widget.onTapWithPosition(details.globalPosition);
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.93 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.getDarkerShade(widget.color, 0.15),
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(widget.icon, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.word,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
                Icon(
                  Icons.info_outline_rounded,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}