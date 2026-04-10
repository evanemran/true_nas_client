import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Subtle perspective grid for a HUD / sci-fi backdrop.
class SciFiGridPainter extends CustomPainter {
  SciFiGridPainter({this.opacity = 0.07});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = AppColors.neonCyan.withValues(alpha: opacity)
      ..strokeWidth = 1;

    const step = 40.0;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }

    final diag = Paint()
      ..color = AppColors.neonViolet.withValues(alpha: opacity * 0.6)
      ..strokeWidth = 0.8;
    for (var i = -size.height; i < size.width; i += step * 2) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), diag);
    }
  }

  @override
  bool shouldRepaint(covariant SciFiGridPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}
