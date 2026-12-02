import 'package:flutter/services.dart';

import '../models/split_state.dart';

/// Currency and number formatting without extra packages.
abstract final class Formatters {
  /// Formats [value] with thousands separators and exactly 2 decimals.
  static String amount(double value) {
    final safe = value.isFinite ? value : 0.0;
    final negative = safe < 0;
    final cents = (safe.abs() * 100).round();
    final whole = cents ~/ 100;
    final fraction = (cents % 100).toString().padLeft(2, '0');
    final grouped = _group(whole.toString());
    return '${negative ? '-' : ''}$grouped.$fraction';
  }

  /// Formats [value] with the currency prefix, e.g. "Rs1,234.50" or
  /// "AED 12.00".
  static String money(double value, Currency currency) =>
      '${currency.prefix}${amount(value)}';

  /// Formats a percentage, dropping ".0" for whole numbers.
  static String percent(double value) {
    final rounded = (value * 10).round() / 10;
    return rounded == rounded.roundToDouble()
        ? '${rounded.toInt()}%'
        : '${rounded.toStringAsFixed(1)}%';
  }

  /// Parses user input; empty or invalid input becomes 0.
  static double parseAmount(String text) {
    final cleaned = text.replaceAll(',', '.').trim();
    if (cleaned.isEmpty || cleaned == '.') return 0;
    final parsed = double.tryParse(cleaned);
    if (parsed == null || !parsed.isFinite || parsed < 0) return 0;
    return parsed;
  }

  static String _group(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final fromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write(',');
    }
    return buffer.toString();
  }
}

/// Allows only digits and a single decimal separator with at most
/// [decimalDigits] places. A comma is accepted and converted to a dot.
class DecimalInputFormatter extends TextInputFormatter {
  DecimalInputFormatter({this.decimalDigits = 2, this.maxIntegerDigits = 9})
    : _pattern = RegExp(
        '^\\d{0,$maxIntegerDigits}(\\.\\d{0,$decimalDigits})?\$',
      );

  final int decimalDigits;
  final int maxIntegerDigits;
  final RegExp _pattern;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text.replaceAll(',', '.');
    // A lone leading dot becomes "0." for clarity.
    var selection = newValue.selection;
    if (text.startsWith('.')) {
      text = '0$text';
      selection = TextSelection.collapsed(
        offset: (selection.baseOffset + 1).clamp(0, text.length),
      );
    }
    if (!_pattern.hasMatch(text)) return oldValue;
    return TextEditingValue(
      text: text,
      selection: selection.isValid
          ? TextSelection(
              baseOffset: selection.baseOffset.clamp(0, text.length),
              extentOffset: selection.extentOffset.clamp(0, text.length),
            )
          : TextSelection.collapsed(offset: text.length),
    );
  }
}
