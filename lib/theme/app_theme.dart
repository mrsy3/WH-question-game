import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryDark = Color(0xFF321EB8);
  static const Color primaryMid = Color(0xFF6C3CE9);
  static const Color accentPink = Color(0xFFE05297);
  static const Color accentCyan = Color(0xFF38BDF8);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFF4F3FF);
  static const Color textDark = Color(0xFF1E1B4B);
  static const Color textMuted = Color(0xFF64748B);
  static const Color successGreen = Color(0xFF10B981);
  static const Color dangerRed = Color(0xFFEF4444);
  static const Color goldAmber = Color(0xFFF59E0B);

  static const double maxContentWidth = 480.0;

  static const LinearGradient mainBackgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.52, 1.0],
    colors: [
      Color(0xFF2D1B9E),
      Color(0xFF673AE5),
      Color(0xFFD64B98),
    ],
  );

  static const LinearGradient ctaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF7C4DFF),
      Color(0xFF5B2BE0),
    ],
  );

  // Warna khas tiap kata tanya agar konsisten di Home & Game
  static const Map<String, Color> whColors = {
    'What': Color(0xFFF97316),
    'Where': Color(0xFF10B981),
    'When': Color(0xFF3B82F6),
    'Who': Color(0xFFEC4899),
    'Why': Color(0xFF8B5CF6),
    'Which': Color(0xFF0D9488),
    'Whose': Color(0xFFEF4444),
    'How': Color(0xFFEAB308),
  };

  static Color getDarkerShade(Color color, [double amount = 0.2]) {
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  static Color getLighterShade(Color color, [double amount = 0.14]) {
    final hsl = HSLColor.fromColor(color);
    final hslLight =
        hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }
}