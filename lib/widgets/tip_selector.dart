import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/split_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'section_card.dart';

/// Preset tip chips plus a "Custom" chip that reveals a 0–50% slider.
class TipSelector extends StatelessWidget {
  const TipSelector({
    super.key,
    required this.tipPercent,
    required this.isCustom,
    required this.onPresetSelected,
    required this.onCustomSelected,
    required this.onCustomChanged,
  });

  final double tipPercent;
  final bool isCustom;
  final ValueChanged<int> onPresetSelected;
  final VoidCallback onCustomSelected;
  final ValueChanged<double> onCustomChanged;

  static Key presetKey(int percent) => Key('tip-$percent');
  static const Key customKey = Key('tip-custom');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = TipporaColors.of(context);

    return SectionCard(
      title: 'Tip',
      icon: Icons.volunteer_activism_rounded,
      trailing: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Text(
          Formatters.percent(tipPercent),
          key: ValueKey(tipPercent),
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.accent,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              const columns = 4;
              const spacing = Gap.s;
              // Clamp at 0: the first frame can arrive with zero width
              // (before the Android surface is sized), which would otherwise
              // yield a negative width and an invalid BoxConstraints.
              // Floor to avoid sub-pixel overflow pushing a chip to a new row.
              final width = math.max(
                0.0,
                ((constraints.maxWidth - spacing * (columns - 1)) / columns)
                    .floorToDouble(),
              );
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final p in SplitState.presetTips)
                    SizedBox(
                      width: width,
                      child: _TipChip(
                        key: presetKey(p),
                        label: '$p%',
                        selected: !isCustom && tipPercent == p,
                        onTap: () => onPresetSelected(p),
                      ),
                    ),
                  SizedBox(
                    width: width,
                    child: _TipChip(
                      key: customKey,
                      label: 'Custom',
                      icon: Icons.tune_rounded,
                      selected: isCustom,
                      onTap: onCustomSelected,
                    ),
                  ),
                ],
              );
            },
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: isCustom
                ? Padding(
                    padding: const EdgeInsets.only(top: Gap.m),
                    child: _CustomSlider(
                      value: tipPercent,
                      onChanged: onCustomChanged,
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _TipChip extends StatelessWidget {
  const _TipChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        height: 48,
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          border: Border.all(
            color: selected
                ? scheme.primary
                : scheme.outlineVariant.withValues(alpha: 0.5),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: scheme.primary.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : const [],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.chip),
            onTap: onTap,
            child: Center(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 240),
                // Based on the theme so it keeps the platform font family.
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                  color: fg,
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 16, color: fg),
                        const SizedBox(width: Gap.xs),
                      ],
                      Text(label),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomSlider extends StatelessWidget {
  const _CustomSlider({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = TipporaColors.of(context);
    final clamped = value.clamp(0.0, SplitState.maxCustomTip);

    return Container(
      padding: const EdgeInsets.fromLTRB(Gap.m, Gap.s, Gap.s, Gap.s),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Row(
        children: [
          Text('0%', style: TextStyle(color: colors.muted)),
          Expanded(
            child: Slider(
              value: clamped,
              min: 0,
              max: SplitState.maxCustomTip,
              divisions: SplitState.maxCustomTip.toInt(),
              label: Formatters.percent(clamped),
              onChanged: onChanged,
            ),
          ),
          Text('50%', style: TextStyle(color: colors.muted)),
          const SizedBox(width: Gap.s),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 56,
            padding: const EdgeInsets.symmetric(vertical: Gap.s),
            decoration: BoxDecoration(
              color: colors.accent,
              borderRadius: BorderRadius.circular(AppRadius.chip - 4),
            ),
            alignment: Alignment.center,
            child: Text(
              Formatters.percent(clamped),
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onAccent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
