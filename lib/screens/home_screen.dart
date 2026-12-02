import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/split_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/bill_input.dart';
import '../widgets/currency_picker.dart';
import '../widgets/entrance.dart';
import '../widgets/options_card.dart';
import '../widgets/people_stepper.dart';
import '../widgets/result_card.dart';
import '../widgets/tip_selector.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.controller});

  /// Optional injected controller (handy for tests).
  final SplitController? controller;

  static const double maxContentWidth = 520;
  static const Key resetKey = Key('reset-button');

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final SplitController _split = widget.controller ?? SplitController();
  final TextEditingController _billText = TextEditingController();
  final FocusNode _billFocus = FocusNode();
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  double _resetTurns = 0;

  @override
  void dispose() {
    if (widget.controller == null) _split.dispose();
    _billText.dispose();
    _billFocus.dispose();
    _entrance.dispose();
    super.dispose();
  }

  void _reset() {
    HapticFeedback.lightImpact();
    _billFocus.unfocus();
    _billText.clear();
    _split.reset();
    setState(() => _resetTurns -= 1);
  }

  Future<void> _pickCurrency() async {
    _billFocus.unfocus();
    final picked = await showCurrencyPicker(
      context,
      selected: _split.state.currency,
    );
    if (picked != null) _split.setCurrency(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget section(int index, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: Gap.m),
      child: FadeSlideIn(animation: _entrance, index: index, child: child),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle(theme.brightness),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: HomeScreen.maxContentWidth,
                ),
                child: ListenableBuilder(
                  listenable: _split,
                  builder: (context, _) {
                    final state = _split.state;
                    final result = _split.result;
                    return SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(
                        Gap.m + Gap.xs,
                        Gap.m,
                        Gap.m + Gap.xs,
                        Gap.l + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          section(
                            0,
                            const Padding(
                              padding: EdgeInsets.only(
                                top: Gap.s,
                                bottom: Gap.s,
                              ),
                              child: AppHeader(),
                            ),
                          ),
                          section(
                            1,
                            ResultCard(
                              state: state,
                              result: result,
                              resetCount: _split.resetCount,
                            ),
                          ),
                          section(
                            2,
                            BillInput(
                              controller: _billText,
                              focusNode: _billFocus,
                              currency: state.currency,
                              onChanged: _split.setBillText,
                            ),
                          ),
                          section(
                            3,
                            TipSelector(
                              tipPercent: state.tipPercent,
                              isCustom: state.isCustomTip,
                              onPresetSelected: (p) {
                                HapticFeedback.selectionClick();
                                _split.selectPresetTip(p);
                              },
                              onCustomSelected: () {
                                HapticFeedback.selectionClick();
                                _split.selectCustomTip();
                              },
                              onCustomChanged: _split.setCustomTip,
                            ),
                          ),
                          section(
                            4,
                            PeopleStepper(
                              people: state.people,
                              onIncrement: _split.incrementPeople,
                              onDecrement: _split.decrementPeople,
                            ),
                          ),
                          section(
                            5,
                            OptionsCard(
                              roundUp: state.roundUp,
                              currency: state.currency,
                              onRoundUpChanged: _split.setRoundUp,
                              onCurrencyTap: _pickCurrency,
                            ),
                          ),
                          section(
                            6,
                            OutlinedButton.icon(
                              key: HomeScreen.resetKey,
                              onPressed: _reset,
                              icon: AnimatedRotation(
                                turns: _resetTurns,
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeOutCubic,
                                child: const Icon(Icons.refresh_rounded),
                              ),
                              label: const Text('Reset'),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
