import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'animated_helpers.dart';

class GameBackground extends StatelessWidget {
  final Widget child;
  final bool showFloatingGlyphs;

  const GameBackground({
    super.key,
    required this.child,
    this.showFloatingGlyphs = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.mainBackgroundGradient,
      ),
      child: Stack(
        children: [
          // Soft glowing ambient orbs
          Positioned(
            top: -75,
            right: -55,
            child: FloatingWidget(
              distance: 10,
              duration: const Duration(milliseconds: 3400),
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.14),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -95,
            left: -65,
            child: FloatingWidget(
              distance: -12,
              duration: const Duration(milliseconds: 4000),
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFF88D1).withValues(alpha: 0.2),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (showFloatingGlyphs) ...[
            Positioned(
              top: 90,
              left: 24,
              child: FloatingWidget(
                distance: 6,
                duration: const Duration(milliseconds: 2900),
                child: Transform.rotate(
                  angle: -0.2,
                  child: Text(
                    '?',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 185,
              right: 26,
              child: FloatingWidget(
                distance: -7,
                duration: const Duration(milliseconds: 3100),
                child: Transform.rotate(
                  angle: 0.22,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 28,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 120,
              right: 22,
              child: FloatingWidget(
                distance: 8,
                duration: const Duration(milliseconds: 3600),
                child: Transform.rotate(
                  angle: 0.18,
                  child: Text(
                    'WH',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white.withValues(alpha: 0.07),
                    ),
                  ),
                ),
              ),
            ),
          ],
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
