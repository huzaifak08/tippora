import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/split_state.dart';
import '../theme/app_theme.dart';
import 'section_card.dart';

/// − / + stepper for the number of people (1–50).
class PeopleStepper extends StatelessWidget {
  const PeopleStepper({
    super.key,
    required this.people,
    required this.onIncrement,
    required this.onDecrement,
  });

  final int people;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  static const Key incrementKey = Key('people-increment');
  static const Key decrementKey = Key('people-decrement');
  static const Key countKey = Key('people-count');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = TipporaColors.of(context);
    final canDec = people > SplitState.minPeople;
    final canInc = people < SplitState.maxPeople;

    return SectionCard(
      title: 'Number of people',
      icon: Icons.groups_rounded,
      child: Row(
        children: [
          Expanded(
            child: Text(
              people == 1 ? 'Just you' : 'Splitting $people ways',
              style: theme.textTheme.bodyLarge?.copyWith(color: colors.muted),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(Gap.xs),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadius.tile + 4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RoundButton(
                  key: decrementKey,
                  icon: Icons.remove_rounded,
                  tooltip: 'Remove person',
                  onPressed: canDec
                      ? () {
                          HapticFeedback.selectionClick();
                          onDecrement();
                        }
                      : null,
                ),
                SizedBox(
                  width: 56,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(
                        scale: Tween(begin: 0.6, end: 1.0).animate(anim),
                        child: child,
                      ),
                    ),
                    child: Text(
                      '$people',
                      key: ValueKey(people),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                _RoundButton(
                  key: incrementKey,
                  icon: Icons.add_rounded,
                  tooltip: 'Add person',
                  filled: true,
                  onPressed: canInc
                      ? () {
                          HapticFeedback.selectionClick();
                          onIncrement();
                        }
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = IconButton.styleFrom(
      fixedSize: const Size(48, 48),
      backgroundColor: filled ? scheme.primary : scheme.surfaceContainerLow,
      foregroundColor: filled ? scheme.onPrimary : scheme.onSurface,
      disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.06),
      disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
    );
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: style,
      icon: Icon(icon),
    );
  }
}
