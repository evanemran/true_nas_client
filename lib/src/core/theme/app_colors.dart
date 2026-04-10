import 'package:flutter/material.dart';

/// Neutral modern palette.
abstract final class AppColors {
  static const Color voidBlack = Color(0xFF0F1115);
  static const Color deepSpace = Color(0xFF151A22);
  static const Color panel = Color(0xFF1D2430);
  static const Color panelElevated = Color(0xFF242D3C);

  static const Color primary = Color(0xFF6EA8FE);
  static const Color secondary = Color(0xFF8FB5FF);
  static const Color accent = Color(0xFF5A86D6);
  static const Color danger = Color(0xFFEF6C6C);

  static const Color textPrimary = Color(0xFFE9EDF5);
  static const Color textMuted = Color(0xFF98A3B8);

  static const List<Color> chartSpectrum = [primary, secondary, accent];

  // Backward-compatible aliases for older references.
  static const Color neonCyan = primary;
  static const Color neonBlue = secondary;
  static const Color neonViolet = accent;
  static const Color neonMagenta = danger;
}
