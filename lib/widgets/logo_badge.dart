import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The Tippora "T" badge with its coral dot, as used in the header and on
/// the splash screen. Everything scales with [size].
class LogoBadge extends StatelessWidget {
  const LogoBadge({super.key, this.size = 48, this.inverted = false});

  final double size;

  /// White tile with a teal "T", for use on the teal splash background.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final scale = size / 48;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.tile * scale),
        color: inverted ? Colors.white : null,
        gradient: inverted
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppColors.heroLight,
              ),
        boxShadow: [
          BoxShadow(
            color: (inverted ? Colors.black : AppColors.seed).withValues(
              alpha: inverted ? 0.18 : 0.35,
            ),
            blurRadius: 14 * scale,
            offset: Offset(0, 6 * scale),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'T',
            style: TextStyle(
              color: inverted ? AppColors.seed : Colors.white,
              fontSize: 28 * scale,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          Positioned(
            right: 8 * scale,
            top: 8 * scale,
            child: Container(
              width: 9 * scale,
              height: 9 * scale,
              decoration: const BoxDecoration(
                color: AppColors.coral,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
