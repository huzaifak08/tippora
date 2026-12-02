import 'package:flutter/material.dart';

import '../models/split_state.dart';
import '../utils/formatters.dart';

/// Displays a money value that counts up or down when it changes.
class AnimatedAmount extends StatelessWidget {
  const AnimatedAmount({
    super.key,
    required this.value,
    required this.currency,
    this.style,
    this.duration = const Duration(milliseconds: 450),
    this.textAlign,
  });

  final double value;
  final Currency currency;
  final TextStyle? style;
  final Duration duration;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final target = Formatters.money(value, currency);
    return Semantics(
      label: target,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: value),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (context, animated, _) => Text(
          Formatters.money(animated, currency),
          style: style?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          textAlign: textAlign,
          maxLines: 1,
        ),
      ),
    );
  }
}
