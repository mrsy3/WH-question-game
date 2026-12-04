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

  const ChunkyButton({
    super.key,
    required this.child,
    required this.color,
    required this.onPressed,
    this.height = 56,
    this.borderRadius = 18,
    this.padding,
  });

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = widget.onPressed == null;
    final Color effectiveColor =
        isDisabled ? widget.color.withValues(alpha: 0.45) : widget.color;
    final Color shadowColor = AppTheme.getDarkerShade(effectiveColor, 0.18);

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
        padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 16),
        transform: Matrix4.translationValues(0, _isPressed ? 4 : 0, 0),
        decoration: BoxDecoration(
          color: effectiveColor,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: _isPressed || isDisabled
              ? []
              : [
                  BoxShadow(
                    color: shadowColor,
                    offset: const Offset(0, 5),
                    blurRadius: 0,
                  ),
                ],
        ),
        child: Center(child: widget.child),
      ),
    );
  }
}