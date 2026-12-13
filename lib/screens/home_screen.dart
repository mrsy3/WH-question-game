import 'package:flutter/material.dart';
import '../data/score_storage.dart';
import '../data/wh_data.dart';
import '../theme/app_theme.dart';
import '../utils/sound_helper.dart';
import '../widgets/animated_helpers.dart';
import '../widgets/chunky_button.dart';
import '../widgets/game_background.dart';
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
  bool _isMuted = SoundHelper.isMuted;
  late final AnimationController _entranceController;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;

  @override
  void initState() {
    super.initState();
    _loadBestScore();
    SoundHelper.playIntro();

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
    if (mounted) {
      setState(() => _isMuted = SoundHelper.isMuted);
      SoundHelper.playIntro();
    }
    await _loadBestScore();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      (constraints.maxHeight - 28).clamp(0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSoundToggle(),
                        _buildBestScoreBadge(),
                      ],
                    ),
                    const SizedBox(height: 14),
                    FadeTransition(
                      opacity: _headerFade,
                      child: SlideTransition(
                        position: _headerSlide,
                        child: _buildHeroHeader(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FadeTransition(
                      opacity: _cardFade,
                      child: SlideTransition(
                        position: _cardSlide,
                        child: _buildMainCard(),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSoundToggle() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          final muted = SoundHelper.toggleMute();
          setState(() {
            _isMuted = muted;
          });
          // The home screen always resumes its own intro track, even if the
          // last active track before muting was the in-game music.
          if (!muted) SoundHelper.playIntro();
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                _isMuted ? 'Bisukan' : 'Suara',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBestScoreBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.amber.withValues(alpha: 0.28),
            Colors.white.withValues(alpha: 0.16),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.amber.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events_rounded,
              color: Color(0xFFFFD166), size: 18),
          const SizedBox(width: 6),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: _bestScore),
            duration: const Duration(milliseconds: 600),
            builder: (_, val, __) => Text(
              'Terbaik: $val',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroHeader() {
    return Column(
      children: [
        FloatingWidget(
          distance: 6,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.24),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFD166),
                      Color(0xFFF97316),
                    ],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFC2410C).withValues(alpha: 0.45),
                      offset: const Offset(0, 5),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    '?',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    size: 13,
                    color: AppTheme.primaryMid,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'WH-Quest',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: -0.6,
            shadows: [
              Shadow(
                color: Colors.black26,
                offset: Offset(0, 3),
                blurRadius: 8,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          child: Text(
            'Kuis seru kata tanya bahasa Inggris',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.95),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMainCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryMid.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  size: 18,
                  color: AppTheme.primaryMid,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Kenali 8 Kata Tanya',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Ketuk kartu untuk melihat fungsi & contoh kalimat',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          _buildWordGrid(),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.surfaceSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.primaryMid.withValues(alpha: 0.12),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _MiniRuleItem(
                  icon: Icons.quiz_rounded,
                  label: '10 Soal',
                  color: AppTheme.primaryMid,
                ),
                _MiniDivider(),
                _MiniRuleItem(
                  icon: Icons.favorite_rounded,
                  label: '3 Nyawa',
                  color: Color(0xFFFF4D6D),
                ),
                _MiniDivider(),
                _MiniRuleItem(
                  icon: Icons.timer_rounded,
                  label: '15d / Soal',
                  color: Color(0xFFF59E0B),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ChunkyButton(
            height: 58,
            color: AppTheme.primaryMid,
            onPressed: _startGame,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                SizedBox(width: 8),
                Text(
                  'Mulai Main Sekarang',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ],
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
                  meaning: firstItem.meaning,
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
                        meaning: secondItem.meaning,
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

class _MiniRuleItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MiniRuleItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark,
          ),
        ),
      ],
    );
  }
}

class _MiniDivider extends StatelessWidget {
  const _MiniDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 14,
      color: AppTheme.primaryMid.withValues(alpha: 0.18),
    );
  }
}

class _AnimatedWhTile extends StatefulWidget {
  final int index;
  final String word;
  final String meaning;
  final IconData icon;
  final Color color;
  final ValueChanged<Offset> onTapWithPosition;

  const _AnimatedWhTile({
    required this.index,
    required this.word,
    required this.meaning,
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
    final shortMeaning = widget.meaning.split('/').first.trim();

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 350 + (widget.index * 55)),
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          transform: Matrix4.translationValues(0, _pressed ? 2.5 : 0, 0),
          height: 52,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(15),
            boxShadow: _pressed
                ? []
                : [
                    BoxShadow(
                      color: AppTheme.getDarkerShade(widget.color, 0.17),
                      offset: const Offset(0, 3.5),
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 22,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.22),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(widget.icon, color: Colors.white, size: 17),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.word,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              shortMeaning,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontWeight: FontWeight.w600,
                                fontSize: 10.5,
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white.withValues(alpha: 0.85),
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
