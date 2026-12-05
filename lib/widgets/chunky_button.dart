import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/sound_helper.dart';

class ChunkyButton extends StatefulWidget {
  final Widget child;
  final Color color;
  final VoidCallback? onPressed;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;

  const ChunkyButton({
    super.key,
    required this.child,
    required this.color,
    required this.onPressed,
    this.height = 56,
    this.borderRadius = 18,
    this.padding,
    this.borderColor,
  });

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = widget.onPressed == null;
    final Color effectiveColor = widget.color;
    final Color shadowColor = AppTheme.getDarkerShade(effectiveColor, 0.18);
    final Color highlightColor = Colors.white.withValues(alpha: 0.22);

    return GestureDetector(
      onTapDown: isDisabled
          ? null
          : (_) {
              SoundHelper.playClick();
              setState(() => _isPressed = true);
            },
      onTapUp: isDisabled
          ? null
          : (_) {
              setState(() => _isPressed = false);
              widget.onPressed?.call();
            },
      onTapCancel: isDisabled ? null : () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        height: widget.height,
        transform: Matrix4.translationValues(0, _isPressed ? 4 : 0, 0),
        decoration: BoxDecoration(
          color: effectiveColor,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: widget.borderColor != null
              ? Border.all(color: widget.borderColor!, width: 2)
              : null,
          boxShadow: _isPressed
              ? []
              : [
                  BoxShadow(
                    color: shadowColor,
                    offset: Offset(0, isDisabled ? 3 : 5),
                    blurRadius: 0,
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: Stack(
            children: [
              // Subtle top glossy highlight for 3D tactile feel
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: widget.height * 0.42,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        highlightColor,
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding:
                    widget.padding ?? const EdgeInsets.symmetric(horizontal: 16),
                child: Center(child: widget.child),
              ),
            ],
          ),
        ),
      ),
    );
  }
}