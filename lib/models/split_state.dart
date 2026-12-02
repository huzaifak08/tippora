import 'package:flutter/foundation.dart';

/// A currency the user can pick. Kept in memory only.
@immutable
class Currency {
  const Currency({
    required this.code,
    required this.symbol,
    required this.name,
  });

  final String code;
  final String symbol;
  final String name;

  /// Symbols that are words (e.g. "AED") read better with a trailing space.
  String get prefix => symbol.length > 1 ? '$symbol ' : symbol;

  static const Currency pkr = Currency(
    code: 'PKR',
    symbol: 'Rs',
    name: 'Pakistani Rupee',
  );
  static const Currency usd = Currency(
    code: 'USD',
    symbol: r'$',
    name: 'US Dollar',
  );
  static const Currency eur = Currency(code: 'EUR', symbol: '€', name: 'Euro');
  static const Currency gbp = Currency(
    code: 'GBP',
    symbol: '£',
    name: 'British Pound',
  );
  static const Currency inr = Currency(
    code: 'INR',
    symbol: '₹',
    name: 'Indian Rupee',
  );
  static const Currency aed = Currency(
    code: 'AED',
    symbol: 'AED',
    name: 'UAE Dirham',
  );
  static const Currency sar = Currency(
    code: 'SAR',
    symbol: 'SAR',
    name: 'Saudi Riyal',
  );

  static const List<Currency> all = [pkr, usd, eur, gbp, inr, aed, sar];

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

/// Immutable input state for a split, plus the pure calculation.
@immutable
class SplitState {
  const SplitState({
    this.bill = 0,
    this.tipPercent = 15,
    this.isCustomTip = false,
    this.people = 1,
    this.roundUp = false,
    this.currency = Currency.pkr,
  });

  static const List<int> presetTips = [0, 5, 10, 15, 18, 20, 25];
  static const int minPeople = 1;
  static const int maxPeople = 50;
  static const double maxCustomTip = 50;

  final double bill;
  final double tipPercent;
  final bool isCustomTip;
  final int people;
  final bool roundUp;
  final Currency currency;

  bool get canDecrement => people > minPeople;
  bool get canIncrement => people < maxPeople;

  SplitState copyWith({
    double? bill,
    double? tipPercent,
    bool? isCustomTip,
    int? people,
    bool? roundUp,
    Currency? currency,
  }) {
    return SplitState(
      bill: bill ?? this.bill,
      tipPercent: tipPercent ?? this.tipPercent,
      isCustomTip: isCustomTip ?? this.isCustomTip,
      people: people ?? this.people,
      roundUp: roundUp ?? this.roundUp,
      currency: currency ?? this.currency,
    );
  }

  SplitResult get result => SplitCalculator.calculate(
    bill: bill,
    tipPercent: tipPercent,
    people: people,
    roundUp: roundUp,
  );

  @override
  bool operator ==(Object other) =>
      other is SplitState &&
      other.bill == bill &&
      other.tipPercent == tipPercent &&
      other.isCustomTip == isCustomTip &&
      other.people == people &&
      other.roundUp == roundUp &&
      other.currency == currency;

  @override
  int get hashCode =>
      Object.hash(bill, tipPercent, isCustomTip, people, roundUp, currency);
}

/// Output of a split. All amounts are in major units (e.g. dollars).
@immutable
class SplitResult {
  const SplitResult({
    required this.tip,
    required this.total,
    required this.perPerson,
    required this.tipPerPerson,
    required this.roundUpExtra,
    required this.roundUpExtraPerPerson,
  });

  /// Tip on the whole bill.
  final double tip;

  /// Bill plus tip, before any rounding.
  final double total;

  /// What each person pays (rounded up if enabled).
  final double perPerson;

  /// Each person's share of the tip.
  final double tipPerPerson;

  /// Extra collected across the whole group because of rounding up.
  final double roundUpExtra;

  /// Extra each person pays because of rounding up.
  final double roundUpExtraPerPerson;

  /// What the group pays in total (equals [total] unless rounding up).
  double get collected => total + roundUpExtra;
}

/// Pure calculation logic. Works in integer cents to avoid floating point
/// drift, then converts back to major units at the edge.
abstract final class SplitCalculator {
  static SplitResult calculate({
    required double bill,
    required double tipPercent,
    required int people,
    bool roundUp = false,
  }) {
    final safeBill = bill.isFinite && bill > 0 ? bill : 0.0;
    final safeTip = tipPercent.isFinite && tipPercent > 0 ? tipPercent : 0.0;
    final safePeople = people < 1 ? 1 : people;

    final billCents = (safeBill * 100).round();
    final tipCents = (billCents * safeTip / 100).round();
    final totalCents = billCents + tipCents;

    final exactPerPersonCents = totalCents / safePeople;
    final tipPerPersonCents = tipCents / safePeople;

    double perPersonCents = exactPerPersonCents;
    double extraPerPersonCents = 0;
    if (roundUp && totalCents > 0) {
      // Integer ceiling division to the nearest whole unit (100 cents).
      final unitDivisor = 100 * safePeople;
      final wholeUnits = (totalCents + unitDivisor - 1) ~/ unitDivisor;
      perPersonCents = wholeUnits * 100.0;
      extraPerPersonCents = perPersonCents - exactPerPersonCents;
    }

    return SplitResult(
      tip: tipCents / 100,
      total: totalCents / 100,
      perPerson: perPersonCents / 100,
      tipPerPerson: tipPerPersonCents / 100,
      roundUpExtra: roundUp && totalCents > 0
          ? (perPersonCents * safePeople - totalCents) / 100
          : 0,
      roundUpExtraPerPerson: extraPerPersonCents / 100,
    );
  }
}
