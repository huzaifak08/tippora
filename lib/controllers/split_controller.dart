import 'package:flutter/foundation.dart';

import '../models/split_state.dart';
import '../utils/formatters.dart';

/// Holds the in-memory [SplitState] and exposes intent methods to the UI.
class SplitController extends ChangeNotifier {
  SplitController([SplitState initial = const SplitState()]) : _state = initial;

  SplitState _state;
  SplitState get state => _state;
  SplitResult get result => _state.result;

  /// Bumped on every reset so widgets can clear local UI state.
  int _resetCount = 0;
  int get resetCount => _resetCount;

  void _update(SplitState next) {
    if (next == _state) return;
    _state = next;
    notifyListeners();
  }

  void setBillText(String text) =>
      _update(_state.copyWith(bill: Formatters.parseAmount(text)));

  void selectPresetTip(int percent) => _update(
    _state.copyWith(tipPercent: percent.toDouble(), isCustomTip: false),
  );

  void selectCustomTip() => _update(_state.copyWith(isCustomTip: true));

  void setCustomTip(double percent) => _update(
    _state.copyWith(
      tipPercent: percent.clamp(0, SplitState.maxCustomTip).roundToDouble(),
      isCustomTip: true,
    ),
  );

  void incrementPeople() {
    if (!_state.canIncrement) return;
    _update(_state.copyWith(people: _state.people + 1));
  }

  void decrementPeople() {
    if (!_state.canDecrement) return;
    _update(_state.copyWith(people: _state.people - 1));
  }

  void setRoundUp(bool value) => _update(_state.copyWith(roundUp: value));

  void setCurrency(Currency currency) =>
      _update(_state.copyWith(currency: currency));

  void reset() {
    _resetCount++;
    _state = const SplitState();
    notifyListeners();
  }
}
