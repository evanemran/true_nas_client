import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Rounded modern card container.
class SciFiCard extends StatelessWidget {
  const SciFiCard({
    super.key,
    required this.child,
    this.padding,
    this.accent = AppColors.primary,
    this.radius = 20,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color accent;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: r,
        border: Border.all(
          color: AppColors.textMuted.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Container(
        padding: padding ?? const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}
