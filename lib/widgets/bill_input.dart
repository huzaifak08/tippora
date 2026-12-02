import 'package:flutter/material.dart';

import '../models/split_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'section_card.dart';

/// Bill amount field with a currency prefix and strict decimal input.
class BillInput extends StatelessWidget {
  const BillInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.currency,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final Currency currency;
  final ValueChanged<String> onChanged;

  static const Key fieldKey = Key('bill-input');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = TipporaColors.of(context);
    final amountStyle = theme.textTheme.headlineSmall?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return SectionCard(
      title: 'Bill amount',
      icon: Icons.receipt_long_rounded,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          key: fieldKey,
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => focusNode.unfocus(),
          onTapOutside: (_) => focusNode.unfocus(),
          inputFormatters: [DecimalInputFormatter()],
          style: amountStyle,
          cursorWidth: 2.5,
          decoration: InputDecoration(
            hintText: '0.00',
            hintStyle: amountStyle?.copyWith(color: colors.muted),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: Gap.m, right: Gap.s),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  currency.symbol,
                  key: ValueKey(currency.code),
                  style: amountStyle?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0),
            suffixIcon: AnimatedOpacity(
              opacity: value.text.isEmpty ? 0 : 1,
              duration: const Duration(milliseconds: 150),
              child: IconButton(
                tooltip: 'Clear',
                icon: const Icon(Icons.cancel_rounded),
                color: colors.muted,
                onPressed: value.text.isEmpty
                    ? null
                    : () {
                        controller.clear();
                        onChanged('');
                      },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
