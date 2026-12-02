import 'package:flutter/material.dart';

import '../models/split_state.dart';
import '../theme/app_theme.dart';
import 'section_card.dart';

/// Round-up toggle and currency selector.
class OptionsCard extends StatelessWidget {
  const OptionsCard({
    super.key,
    required this.roundUp,
    required this.currency,
    required this.onRoundUpChanged,
    required this.onCurrencyTap,
  });

  final bool roundUp;
  final Currency currency;
  final ValueChanged<bool> onRoundUpChanged;
  final VoidCallback onCurrencyTap;

  static const Key roundUpKey = Key('round-up-switch');
  static const Key currencyKey = Key('currency-tile');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = TipporaColors.of(context);

    return SectionCard(
      title: 'Options',
      icon: Icons.tune_rounded,
      child: Column(
        children: [
          _OptionRow(
            icon: Icons.arrow_upward_rounded,
            title: 'Round up per person',
            subtitle: 'Each share rounds up to a whole ${currency.symbol}',
            onTap: () => onRoundUpChanged(!roundUp),
            trailing: Switch(
              key: roundUpKey,
              value: roundUp,
              onChanged: onRoundUpChanged,
            ),
          ),
          Divider(
            height: Gap.l,
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
          _OptionRow(
            key: currencyKey,
            icon: Icons.payments_rounded,
            title: 'Currency',
            subtitle: currency.name,
            onTap: onCurrencyTap,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    key: ValueKey(currency.code),
                    padding: const EdgeInsets.symmetric(
                      horizontal: Gap.s + Gap.xs,
                      vertical: Gap.xs + 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      currency.symbol,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: Gap.xs),
                Icon(Icons.chevron_right_rounded, color: colors.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = TipporaColors.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.tile),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Gap.xs),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.chip - 2),
              ),
              child: Icon(icon, size: 20, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: Gap.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.s),
            trailing,
          ],
        ),
      ),
    );
  }
}
