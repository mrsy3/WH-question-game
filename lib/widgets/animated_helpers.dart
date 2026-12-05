import 'dart:math' as math;
import 'package:flutter/material.dart';

/// 1. Animasi melayang naik-turun terus menerus (untuk logo/dekorasi)
class FloatingWidget extends StatefulWidget {
  final Widget child;
  final double distance;
  final Duration duration;

  const FloatingWidget({
    super.key,
    required this.child,
    this.distance = 8.0,
    this.duration = const Duration(milliseconds: 2200),
  });

  @override
  State<FloatingWidget> createState() => _FloatingWidgetState();
}

class _FloatingWidgetState extends State<FloatingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
    _animation = Tween<double>(begin: -widget.distance, end: widget.distance)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, _animation.value),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// 2. Animasi getar kiri-kanan (untuk jawaban salah / waktu habis)
class ShakeWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double offset;

  const ShakeWidget({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 450),
    this.offset = 10.0,
  });

  @override
  State<ShakeWidget> createState() => ShakeWidgetState();
}

class ShakeWidgetState extends State<ShakeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  void shake() {
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        final double sineValue =
            math.sin(3 * 2 * math.pi * _controller.value);
        final double decay = 1.0 - _controller.value;
        return Transform.translate(
          offset: Offset(sineValue * widget.offset * decay, 0),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// 3. Transisi pindah halaman yang halus (Fade + Subtle Scale)
class SmoothPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  SmoothPageRoute({required this.page})
      : super(
          pageBuilder: (_, __, ___) => page,
          transitionDuration: const Duration(milliseconds: 350),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          transitionsBuilder: (_, animation, __, child) {
            final curved =
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
                child: child,
              ),
            );
          },
        );
}
/// 4. Efek ledakan manik-manik berkilau saat tombol diklik
class SparkleBurstOverlay {
  static void show(BuildContext context, Offset globalPosition, Color color) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => _SparkleBurstWidget(
        position: globalPosition,
        baseColor: color,
        onComplete: () => entry.remove(),
      ),
    );

    overlay.insert(entry);
  }
}

class _SparkleBurstWidget extends StatefulWidget {
  final Offset position;
  final Color baseColor;
  final VoidCallback onComplete;

  const _SparkleBurstWidget({
    required this.position,
    required this.baseColor,
    required this.onComplete,
  });

  @override
  State<_SparkleBurstWidget> createState() => _SparkleBurstWidgetState();
}

class _SparkleBurstWidgetState extends State<_SparkleBurstWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_SparkleParticle> _particles;

  @override
  void initState() {
    super.initState();
    final random = math.Random();

    // Membuat 18 manik-manik dengan arah, jarak, ukuran, dan warna kilau bervariasi
    _particles = List.generate(18, (index) {
      final angle = (index / 18) * 2 * math.pi + (random.nextDouble() * 0.35);
      final distance = 36.0 + random.nextDouble() * 48.0;
      final size = 3.5 + random.nextDouble() * 4.5;
      final isDiamond = index % 2 == 0;

      // Kombinasi warna tombol, putih berkilau, dan emas
      final particleColor = index % 3 == 0
          ? Colors.white
          : (index % 3 == 1 ? const Color(0xFFFFD166) : widget.baseColor);

      return _SparkleParticle(
        angle: angle,
        maxDistance: distance,
        size: size,
        color: particleColor,
        isDiamond: isDiamond,
      );
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward().whenComplete(widget.onComplete);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          final progress = Curves.easeOutCubic.transform(_controller.value);
          final opacity = (1.0 - _controller.value).clamp(0.0, 1.0);
          return CustomPaint(
            size: Size.infinite,
            painter: _SparklePainter(
              center: widget.position,
              particles: _particles,
              progress: progress,
              opacity: opacity,
            ),
          );
        },
      ),
    );
  }
}

class _SparkleParticle {
  final double angle;
  final double maxDistance;
  final double size;
  final Color color;
  final bool isDiamond;

  const _SparkleParticle({
    required this.angle,
    required this.maxDistance,
    required this.size,
    required this.color,
    required this.isDiamond,
  });
}

class _SparklePainter extends CustomPainter {
  final Offset center;
  final List<_SparkleParticle> particles;
  final double progress;
  final double opacity;

  const _SparklePainter({
    required this.center,
    required this.particles,
    required this.progress,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final currentDist = p.maxDistance * progress;
      final dx = center.dx + math.cos(p.angle) * currentDist;
      // Sedikit efek gravitasi turun di akhir animasi
      final dy = center.dy +
          math.sin(p.angle) * currentDist +
          (14.0 * progress * progress);

      final currentSize = p.size * (1.0 - (progress * 0.45));
      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      // Efek pendaran kilau (glow) di sekitar manik-manik
      final glowPaint = Paint()
        ..color = p.color.withValues(alpha: opacity * 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

      if (p.isDiamond) {
        // Bentuk bintang/berlian 4 sisi berkilau
        final path = Path()
          ..moveTo(dx, dy - currentSize * 1.4)
          ..lineTo(dx + currentSize * 0.6, dy)
          ..lineTo(dx, dy + currentSize * 1.4)
          ..lineTo(dx - currentSize * 0.6, dy)
          ..close();
        canvas.drawPath(path, glowPaint);
        canvas.drawPath(path, paint);
      } else {
        // Bentuk manik-manik bulat
        canvas.drawCircle(Offset(dx, dy), currentSize * 1.3, glowPaint);
        canvas.drawCircle(Offset(dx, dy), currentSize, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) => true;
}

/// 5. Animasi denyut lembut (untuk timer kritis atau badge perhatian)
class PulseWidget extends StatefulWidget {
  final Widget child;
  final bool active;
  final double maxScale;
  final Duration duration;

  const PulseWidget({
    super.key,
    required this.child,
    this.active = true,
    this.maxScale = 1.08,
    this.duration = const Duration(milliseconds: 600),
  });

  @override
  State<PulseWidget> createState() => _PulseWidgetState();
}

class _PulseWidgetState extends State<PulseWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    if (widget.active) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant PulseWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        final scale = 1.0 +
            (widget.maxScale - 1.0) *
                Curves.easeInOut.transform(_controller.value);
        return Transform.scale(scale: scale, child: child);
      },
      child: widget.child,
    );
  }
}

/// 6. Efek konfeti perayaan untuk layar hasil
class ConfettiBurst extends StatefulWidget {
  final bool active;

  const ConfettiBurst({super.key, this.active = true});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiPiece> _pieces;

  static const _colors = [
    Color(0xFFFFD166),
    Color(0xFF34D399),
    Color(0xFF60A5FA),
    Color(0xFFF472B6),
    Color(0xFFA78BFA),
    Color(0xFFFB923C),
  ];

  @override
  void initState() {
    super.initState();
    final random = math.Random(42);
    _pieces = List.generate(38, (i) {
      return _ConfettiPiece(
        xRatio: random.nextDouble(),
        startY: -0.05 - random.nextDouble() * 0.35,
        speed: 0.65 + random.nextDouble() * 0.65,
        swayAmp: 12.0 + random.nextDouble() * 22.0,
        swayFreq: 2.0 + random.nextDouble() * 3.0,
        rotationSpeed: (random.nextDouble() - 0.5) * 8.0,
        width: 6.0 + random.nextDouble() * 6.0,
        height: 10.0 + random.nextDouble() * 8.0,
        color: _colors[i % _colors.length],
        isCircle: i % 5 == 0,
      );
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );
    if (widget.active) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          if (_controller.isCompleted) return const SizedBox.shrink();
          return CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(
              pieces: _pieces,
              t: _controller.value,
            ),
          );
        },
      ),
    );
  }
}

class _ConfettiPiece {
  final double xRatio;
  final double startY;
  final double speed;
  final double swayAmp;
  final double swayFreq;
  final double rotationSpeed;
  final double width;
  final double height;
  final Color color;
  final bool isCircle;

  const _ConfettiPiece({
    required this.xRatio,
    required this.startY,
    required this.speed,
    required this.swayAmp,
    required this.swayFreq,
    required this.rotationSpeed,
    required this.width,
    required this.height,
    required this.color,
    required this.isCircle,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiPiece> pieces;
  final double t;

  const _ConfettiPainter({required this.pieces, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final fadeOut = t > 0.7 ? ((1.0 - t) / 0.3).clamp(0.0, 1.0) : 1.0;

    for (final p in pieces) {
      final y = (p.startY + t * p.speed * 1.35) * size.height;
      if (y < -24 || y > size.height + 24) continue;
      final x = p.xRatio * size.width +
          math.sin(t * math.pi * p.swayFreq + p.xRatio * 6) * p.swayAmp;

      final paint = Paint()
        ..color = p.color.withValues(alpha: 0.9 * fadeOut)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * p.rotationSpeed);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.width * 0.55, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.width,
              height: p.height,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.t != t;
}