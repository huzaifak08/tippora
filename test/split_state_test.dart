import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tippora/controllers/split_controller.dart';
import 'package:tippora/models/split_state.dart';
import 'package:tippora/utils/formatters.dart';

void main() {
  group('SplitCalculator', () {
    test('zero bill gives all zeros', () {
      final r = SplitCalculator.calculate(bill: 0, tipPercent: 20, people: 4);
      expect(r.tip, 0);
      expect(r.total, 0);
      expect(r.perPerson, 0);
      expect(r.tipPerPerson, 0);
      expect(r.roundUpExtra, 0);
    });

    test('zero bill with round up stays zero', () {
      final r = SplitCalculator.calculate(
        bill: 0,
        tipPercent: 15,
        people: 3,
        roundUp: true,
      );
      expect(r.perPerson, 0);
      expect(r.roundUpExtra, 0);
    });

    test('one person pays bill plus tip', () {
      final r = SplitCalculator.calculate(bill: 100, tipPercent: 15, people: 1);
      expect(r.tip, 15);
      expect(r.total, 115);
      expect(r.perPerson, 115);
      expect(r.tipPerPerson, 15);
    });

    test('many people split evenly', () {
      final r = SplitCalculator.calculate(bill: 250, tipPercent: 20, people: 5);
      expect(r.tip, 50);
      expect(r.total, 300);
      expect(r.perPerson, 60);
      expect(r.tipPerPerson, 10);
    });

    test('maximum of 50 people', () {
      final r = SplitCalculator.calculate(
        bill: 1000,
        tipPercent: 10,
        people: 50,
      );
      expect(r.perPerson, 22);
      expect(r.tipPerPerson, 2);
    });

    test('custom tip percentage', () {
      final r = SplitCalculator.calculate(bill: 80, tipPercent: 37, people: 2);
      expect(r.tip, closeTo(29.60, 1e-9));
      expect(r.total, closeTo(109.60, 1e-9));
      expect(r.perPerson, closeTo(54.80, 1e-9));
    });

    test('zero tip', () {
      final r = SplitCalculator.calculate(
        bill: 99.99,
        tipPercent: 0,
        people: 3,
      );
      expect(r.tip, 0);
      expect(r.total, closeTo(99.99, 1e-9));
      expect(r.perPerson, closeTo(33.33, 1e-9));
    });

    test('round up per person to the next whole unit', () {
      // 100 + 18% = 118 / 3 = 39.333...
      final r = SplitCalculator.calculate(
        bill: 100,
        tipPercent: 18,
        people: 3,
        roundUp: true,
      );
      expect(r.perPerson, 40);
      expect(r.roundUpExtraPerPerson, closeTo(0.6667, 1e-4));
      expect(r.roundUpExtra, closeTo(2.00, 1e-9));
      expect(r.collected, closeTo(120, 1e-9));
    });

    test('round up leaves exact whole shares unchanged', () {
      final r = SplitCalculator.calculate(
        bill: 250,
        tipPercent: 20,
        people: 5,
        roundUp: true,
      );
      expect(r.perPerson, 60);
      expect(r.roundUpExtra, 0);
      expect(r.roundUpExtraPerPerson, 0);
    });

    test('round up from a single cent over', () {
      final r = SplitCalculator.calculate(
        bill: 10.01,
        tipPercent: 0,
        people: 1,
        roundUp: true,
      );
      expect(r.perPerson, 11);
      expect(r.roundUpExtra, closeTo(0.99, 1e-9));
    });

    test('decimal precision avoids floating point drift', () {
      // 0.1 + 0.2 style values must still come out to exact cents.
      final r = SplitCalculator.calculate(
        bill: 33.33,
        tipPercent: 15,
        people: 3,
      );
      // 33.33 * 0.15 = 4.9995 -> 5.00
      expect(r.tip, 5.00);
      expect(r.total, 38.33);
      expect(Formatters.amount(r.perPerson), '12.78');
      expect(Formatters.amount(r.tipPerPerson), '1.67');
    });

    test('invalid inputs are sanitised', () {
      final r = SplitCalculator.calculate(
        bill: double.nan,
        tipPercent: -5,
        people: 0,
      );
      expect(r.total, 0);
      expect(r.perPerson, 0);
    });
  });

  group('Formatters', () {
    test('amount adds grouping and 2 decimals', () {
      expect(Formatters.amount(0), '0.00');
      expect(Formatters.amount(1234567.5), '1,234,567.50');
      expect(Formatters.amount(999.999), '1,000.00');
    });

    test('money uses the currency prefix', () {
      expect(Formatters.money(12, Currency.usd), r'$12.00');
      expect(Formatters.money(12, Currency.aed), 'AED 12.00');
      expect(Formatters.money(12, Currency.pkr), 'Rs 12.00');
    });

    test('parseAmount treats empty and invalid as 0', () {
      expect(Formatters.parseAmount(''), 0);
      expect(Formatters.parseAmount('.'), 0);
      expect(Formatters.parseAmount('abc'), 0);
      expect(Formatters.parseAmount('12,5'), 12.5);
      expect(Formatters.parseAmount('42.10'), 42.1);
    });
  });

  group('DecimalInputFormatter', () {
    final formatter = DecimalInputFormatter();
    TextEditingValue value(String text) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    TextEditingValue apply(String oldText, String newText) =>
        formatter.formatEditUpdate(value(oldText), value(newText));

    test('allows up to 2 decimals', () {
      expect(apply('12.3', '12.34').text, '12.34');
      expect(apply('12.34', '12.345').text, '12.34');
    });

    test('rejects letters and double dots', () {
      expect(apply('12', '12a').text, '12');
      expect(apply('1.2', '1.2.').text, '1.2');
    });

    test('converts comma and leading dot', () {
      expect(apply('5', '5,').text, '5.');
      expect(apply('', '.').text, '0.');
    });
  });

  group('SplitController', () {
    test('clamps people between 1 and 50', () {
      final c = SplitController();
      c.decrementPeople();
      expect(c.state.people, 1);
      for (var i = 0; i < 60; i++) {
        c.incrementPeople();
      }
      expect(c.state.people, 50);
    });

    test('reset restores defaults', () {
      final c = SplitController()
        ..setBillText('120')
        ..setCustomTip(33)
        ..incrementPeople()
        ..setRoundUp(true)
        ..setCurrency(Currency.eur);
      c.reset();
      expect(c.state, const SplitState());
      expect(c.resetCount, 1);
    });
  });
}
