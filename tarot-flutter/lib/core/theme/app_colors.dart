import 'package:flutter/material.dart';

/// Mystical dark palette: deep indigo background, purple accent, gold highlights.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF12101E);
  static const Color surface = Color(0xFF1C1830);
  static const Color surfaceHigh = Color(0xFF272042);

  static const Color purple = Color(0xFF7C4DFF);
  static const Color purpleDeep = Color(0xFF5E35B1);
  static const Color gold = Color(0xFFE5C07B);
  static const Color goldSoft = Color(0xFFF3D9A4);

  static const Color textPrimary = Color(0xFFEDEAF7);
  static const Color textSecondary = Color(0xFFB4ADC9);
  static const Color danger = Color(0xFFE57373);

  /// Background gradient used across mystical scaffolds.
  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A1430), Color(0xFF12101E), Color(0xFF0B0913)],
  );

  /// Purple→gold accent gradient for buttons and card frames.
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [purple, purpleDeep],
  );
}
