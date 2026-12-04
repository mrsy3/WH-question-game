import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryDark = Color(0xFF3B28CC);
  static const Color primaryMid = Color(0xFF6C3CE9);
  static const Color accentPink = Color(0xFFD9539F);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF1E1B4B);
  static const Color textMuted = Color(0xFF64748B);

  static const LinearGradient mainBackgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF3A24C8),
      Color(0xFF6D3EE8),
      Color(0xFFC8509B),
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
}