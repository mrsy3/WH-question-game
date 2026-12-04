import 'dart:async';
import 'package:flutter/material.dart';
import '../data/score_storage.dart';
import '../data/wh_data.dart';
import '../models/wh_models.dart';
import '../theme/app_theme.dart';
import '../utils/sound_helper.dart';
import '../widgets/animated_helpers.dart';
import '../widgets/chunky_button.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  final int bestScore;

  const GameScreen({super.key, required this.bestScore});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  static const int _maxTime = 15;
  static const int _maxLives = 3;

  final GlobalKey<ShakeWidgetState> _shakeKey = GlobalKey<ShakeWidgetState>();

  late List<QuizQuestion> _questions;
  int _currentIndex = 0;
  int _lives = _maxLives;
  int _score = 0;
  int _correctCount = 0;
  int _lastEarnedPoints = 0;

  int _timeLeft = _maxTime;
  Timer? _timer;

  String? _selectedAnswer;
  bool _isAnswered = false;
  bool _isTimeOut = false;

  // Controller untuk animasi popup +poin melayang
  late final AnimationController _pointsAnimController;
  late final Animation<double> _pointsOpacity;
  late final Animation<Offset> _pointsOffset;

  @override
  void initState() {
    super.initState();
    _questions = WhData.generateBalancedQuestions(totalCount: 10);

    _pointsAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pointsOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 35),
    ]).animate(_pointsAnimController);

    _pointsOffset = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: const Offset(0, -0.8),
    ).animate(CurvedAnimation(
      parent: _pointsAnimController,
      curve: Curves.easeOutCubic,
    ));

    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pointsAnimController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _timeLeft = _maxTime;
      _isTimeOut = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 1) {
        setState(() => _timeLeft--);
      } else {
        timer.cancel();
        _handleTimeOut();
      }
    });
  }

  void _handleTimeOut() {
    if (_isAnswered) return;
    SoundHelper.playWrong();
    _shakeKey.currentState?.shake();
    setState(() {
      _timeLeft = 0;
      _isAnswered = true;
      _isTimeOut = true;
      _selectedAnswer = null;
      _lives--;
    });
  }

  void _handleSelectOption(String option) {
    if (_isAnswered) return;
    _timer?.cancel();

    final currentQ = _questions[_currentIndex];
    final bool isCorrect = option == currentQ.correctWord;

    if (isCorrect) {
      SoundHelper.playCorrect();
      final int earned = 100 + (_timeLeft * 5);
      setState(() {
        _selectedAnswer = option;
        _isAnswered = true;
        _correctCount++;
        _lastEarnedPoints = earned;
        _score += earned;
      });
      _pointsAnimController.forward(from: 0.0);
    } else {
      SoundHelper.playWrong();
      _shakeKey.currentState?.shake();
      setState(() {
        _selectedAnswer = option;
        _isAnswered = true;
        _lives--;
      });
    }
  }

  void _nextStep() {
    if (_lives <= 0) {
      _finishGame(isGameOver: true);
      return;
    }

    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _isAnswered = false;
        _isTimeOut = false;
      });
      _startTimer();
    } else {
      _finishGame(isGameOver: false);
    }
  }

  void _finishGame({required bool isGameOver}) async {
    _timer?.cancel();
    final updatedBest = await ScoreStorage.saveBestScore(_score);
    final finalBest =
        updatedBest > widget.bestScore ? updatedBest : widget.bestScore;

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      SmoothPageRoute(
        page: ResultScreen(
          score: _score,
          correctCount: _correctCount,
          totalQuestions: _questions.length,
          bestScore: finalBest,
          isOutOfLives: isGameOver,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final QuizQuestion question = _questions[_currentIndex];
    final WhWordInfo correctInfo = WhData.getInfoByWord(question.correctWord);
    final bool isCorrect = _selectedAnswer == question.correctWord;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.mainBackgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              children: [
                // 1. TOP HUD dengan animasi skor & nyawa
                _buildTopHud(),
                const SizedBox(height: 12),
                // 2. SMOOTH TIMER BAR
                _buildTimerBar(),
                const SizedBox(height: 18),
                // 3. KARTU PERTANYAAN (Bisa getar saat salah & slide saat ganti soal)
                ShakeWidget(
                  key: _shakeKey,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      final inAnim = Tween<Offset>(
                        begin: const Offset(0.18, 0),
                        end: Offset.zero,
                      ).animate(animation);
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(position: inAnim, child: child),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<int>(_currentIndex),
                      child: _buildQuestionCard(question, correctInfo),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // 4. PILIHAN JAWABAN (2x2 GRID)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: KeyedSubtree(
                    key: ValueKey<int>(_currentIndex),
                    child: _buildOptionsGrid(question),
                  ),
                ),
                const Spacer(),
                // 5. ANIMATED FEEDBACK CARD (Muncul memantul dari bawah)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.35),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: _isAnswered
                      ? _buildFeedbackCard(
                          key: ValueKey('fb_$_currentIndex'),
                          isCorrect: isCorrect,
                          correctInfo: correctInfo,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopHud() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: () {
            SoundHelper.playClick();
            final highest =
                _score > widget.bestScore ? _score : widget.bestScore;
            Navigator.pop(context, highest);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
          ),
        ),
        // Nyawa dengan AnimatedScale saat berkurang
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: List.generate(_maxLives, (index) {
              final bool active = index < _lives;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: AnimatedScale(
                  scale: active ? 1.0 : 0.78,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  child: Icon(
                    active
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: active ? const Color(0xFFFF4D6D) : Colors.white54,
                    size: 20,
                  ),
                ),
              );
            }),
          ),
        ),
        // Skor + Floating Bonus Popup
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bolt_rounded, color: Colors.amber, size: 18),
                  const SizedBox(width: 4),
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: _score),
                    duration: const Duration(milliseconds: 400),
                    builder: (_, val, __) => Text(
                      '$val',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${_currentIndex + 1}/${_questions.length}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            // Floating +poin saat benar
            Positioned(
              bottom: -24,
              left: 4,
              child: FadeTransition(
                opacity: _pointsOpacity,
                child: SlideTransition(
                  position: _pointsOffset,
                  child: Text(
                    '+$_lastEarnedPoints',
                    style: const TextStyle(
                      color: Color(0xFF34D399),
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      shadows: [
                        Shadow(
                          color: Colors.black38,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimerBar() {
    final double progress = _timeLeft / _maxTime;
    final Color barColor = _timeLeft <= 5
        ? const Color(0xFFFF4D6D)
        : (_timeLeft <= 9 ? Colors.amber : const Color(0xFF34D399));

    return Row(
      children: [
        Icon(Icons.timer_rounded, color: barColor, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: progress, end: progress),
              duration: const Duration(milliseconds: 300),
              builder: (_, value, __) => LinearProgressIndicator(
                value: value,
                minHeight: 9,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 30,
          child: Text(
            '${_timeLeft}s',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: barColor,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(QuizQuestion question, WhWordInfo correctInfo) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.chat_bubble_outline_rounded,
                  size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Text(
                'Jawabannya',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F0FF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              question.answerText,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.help_outline_rounded,
                  size: 16, color: Color(0xFFEF4444)),
              const SizedBox(width: 6),
              Text(
                'Pertanyaannya',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              // Slot Kata Tanya membal (pop-in) saat jawaban terungkap
              AnimatedScale(
                scale: _isAnswered ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 280),
                curve: Curves.elasticOut,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: _isAnswered
                        ? correctInfo.color
                        : AppTheme.primaryMid.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isAnswered
                          ? correctInfo.color
                          : AppTheme.primaryMid,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _isAnswered ? question.correctWord : '  ?  ',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: _isAnswered ? Colors.white : AppTheme.primaryMid,
                    ),
                  ),
                ),
              ),
              Text(
                question.questionTail,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsGrid(QuizQuestion question) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: question.options.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 2.25,
      ),
      itemBuilder: (context, index) {
        final String option = question.options[index];
        final Color baseColor =
            AppTheme.whColors[option] ?? AppTheme.primaryMid;

        final bool isThisCorrect = option == question.correctWord;
        final bool isThisSelected = option == _selectedAnswer;

        Color buttonColor = baseColor;
        IconData? statusIcon;

        if (_isAnswered) {
          if (isThisCorrect) {
            buttonColor = baseColor;
            statusIcon = Icons.check_circle_rounded;
          } else if (isThisSelected) {
            buttonColor = const Color(0xFFEF4444);
            statusIcon = Icons.cancel_rounded;
          } else {
            buttonColor = baseColor.withValues(alpha: 0.32);
          }
        }

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.85, end: 1.0),
          duration: Duration(milliseconds: 220 + (index * 55)),
          curve: Curves.easeOutBack,
          builder: (_, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: ChunkyButton(
            height: 64,
            color: buttonColor,
            onPressed: _isAnswered ? null : () => _handleSelectOption(option),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (statusIcon != null) ...[
                  Icon(statusIcon, color: Colors.white, size: 22),
                  const SizedBox(width: 6),
                ],
                Text(
                  option,
                  style: TextStyle(
                    color: _isAnswered && !isThisCorrect && !isThisSelected
                        ? Colors.white.withValues(alpha: 0.65)
                        : Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeedbackCard({
    Key? key,
    required bool isCorrect,
    required WhWordInfo correctInfo,
  }) {
    final Color statusColor =
        isCorrect ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final String titleText = _isTimeOut
        ? 'Waktu habis! Jawaban: ${correctInfo.word}'
        : (isCorrect
            ? 'Tepat sekali! +$_lastEarnedPoints poin'
            : 'Belum tepat, jawaban: ${correctInfo.word}');

    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: statusColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle_rounded : Icons.error_rounded,
                color: statusColor,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  titleText,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${correctInfo.word} =${correctInfo.meaning}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            correctInfo.description,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          ChunkyButton(
            height: 48,
            color: AppTheme.primaryMid,
            onPressed: _nextStep,
            child: Text(
              _lives <= 0
                  ? 'Lihat Hasil'
                  : (_currentIndex + 1 == _questions.length
                      ? 'Selesai'
                      : 'Lanjut'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}