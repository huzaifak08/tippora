import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'logo_badge.dart';

/// "Tippora" wordmark with logo badge and tagline.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = TipporaColors.of(context);
    return Row(
      children: [
        const LogoBadge(),
        const SizedBox(width: Gap.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => LinearGradient(
                  colors: [theme.colorScheme.primary, colors.accent],
                ).createShader(bounds),
                child: Text(
                  'Tippora',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                    height: 1.05,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Split smart, tip right.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
