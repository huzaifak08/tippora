import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/split_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'animated_amount.dart';

/// The hero card showing the per-person amount and a breakdown.
class ResultCard extends StatelessWidget {
  const ResultCard({
    super.key,
    required this.state,
    required this.result,
    required this.resetCount,
  });

  final SplitState state;
  final SplitResult result;
  final int resetCount;

  static const Key perPersonKey = Key('per-person-amount');
  static const Key copyKey = Key('copy-per-person');

  /// Copies the per-person amount as a plain number (no currency symbol or
  /// thousands separators) so it pastes cleanly into payment apps.
  void _copyPerPerson(BuildContext context) {
    final plain = Formatters.amount(result.perPerson).replaceAll(',', '');
    Clipboard.setData(ClipboardData(text: plain));
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Copied ${Formatters.money(result.perPerson, state.currency)}',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = TipporaColors.of(context);
    const onHero = Colors.white;
    final onHeroMuted = Colors.white.withValues(alpha: 0.78);
    final canCopy = result.perPerson > 0;

    return TweenAnimationBuilder<double>(
      // A fresh key on reset replays a short "settle" pulse.
      key: ValueKey(resetCount),
      tween: Tween(begin: resetCount == 0 ? 1.0 : 0.94, end: 1.0),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors.heroGradient,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.heroGradient.last.withValues(alpha: 0.35),
              blurRadius: 32,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Decorative coins.
            const Positioned(
              right: -40,
              top: -50,
              child: _Circle(size: 170, opacity: 0.10),
            ),
            const Positioned(
              right: 50,
              top: 70,
              child: _Circle(size: 60, opacity: 0.08),
            ),
            const Positioned(
              left: -30,
              bottom: -60,
              child: _Circle(size: 140, opacity: 0.06),
            ),
            Padding(
              padding: const EdgeInsets.all(Gap.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Per person',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: onHeroMuted,
                        ),
                      ),
                      const SizedBox(width: Gap.s),
                      const Spacer(),
                      Flexible(
                        flex: 4,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: _Pill(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              transitionBuilder: (child, anim) =>
                                  FadeTransition(
                                    opacity: anim,
                                    child: ScaleTransition(
                                      scale: anim,
                                      child: child,
                                    ),
                                  ),
                              child: Text(
                                '${state.people} ${state.people == 1 ? 'person' : 'people'}'
                                ' · ${Formatters.percent(state.tipPercent)}',
                                key: ValueKey(
                                  '${state.people}-${state.tipPercent}',
                                ),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: onHero,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.s),
                  Semantics(
                    button: true,
                    enabled: canCopy,
                    label: 'Copy per-person amount',
                    excludeSemantics: false,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        key: copyKey,
                        borderRadius: BorderRadius.circular(AppRadius.tile),
                        onTap: canCopy ? () => _copyPerPerson(context) : null,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: AnimatedAmount(
                                  key: perPersonKey,
                                  value: result.perPerson,
                                  currency: state.currency,
                                  style: theme.textTheme.displayMedium
                                      ?.copyWith(color: onHero, fontSize: 48),
                                ),
                              ),
                            ),
                            AnimatedOpacity(
                              opacity: canCopy ? 1 : 0,
                              duration: const Duration(milliseconds: 200),
                              child: Padding(
                                padding: const EdgeInsets.only(left: Gap.s),
                                child: Icon(
                                  Icons.copy_rounded,
                                  size: 22,
                                  color: onHeroMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topLeft,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: state.roundUp && result.roundUpExtra > 0
                          ? Padding(
                              key: const ValueKey('extra'),
                              padding: const EdgeInsets.only(top: Gap.s),
                              child: _Pill(
                                color: colors.accent,
                                child: Text(
                                  '+${Formatters.money(result.roundUpExtraPerPerson, state.currency)}'
                                  ' each from rounding up',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colors.onAccent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox(
                              key: ValueKey('no-extra'),
                              width: double.infinity,
                            ),
                    ),
                  ),
                  const SizedBox(height: Gap.l),
                  Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                  const SizedBox(height: Gap.m),
                  _ResultRow(
                    label: 'Tip amount',
                    value: result.tip,
                    currency: state.currency,
                  ),
                  const SizedBox(height: Gap.s + Gap.xs),
                  _ResultRow(
                    label: 'Total bill (with tip)',
                    value: result.total,
                    currency: state.currency,
                  ),
                  const SizedBox(height: Gap.s + Gap.xs),
                  _ResultRow(
                    label: 'Tip per person',
                    value: result.tipPerPerson,
                    currency: state.currency,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.label,
    required this.value,
    required this.currency,
  });

  final String label;
  final double value;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
        ),
        const SizedBox(width: Gap.s),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: AnimatedAmount(
              value: value,
              currency: currency,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.s + 2, vertical: 5),
      decoration: BoxDecoration(
        color: color ?? Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: child,
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: opacity),
        ),
      ),
    );
  }
}
