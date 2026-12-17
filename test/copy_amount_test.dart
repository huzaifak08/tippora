import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tippora/app.dart';
import 'package:tippora/widgets/bill_input.dart';
import 'package:tippora/widgets/people_stepper.dart';
import 'package:tippora/widgets/result_card.dart';
import 'package:tippora/widgets/tip_selector.dart';

void main() {
  late List<String> copied;

  setUp(() {
    copied = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const TipporaApp(splashDuration: Duration.zero));
    await tester.pumpAndSettle();
  }

  testWidgets('tapping the per-person amount copies a plain number', (
    tester,
  ) async {
    await start(tester);

    // 12,000 + 20% = 14,400 / 3 = 4,800 each.
    await tester.enterText(find.byKey(BillInput.fieldKey), '12000');
    await tester.ensureVisible(find.byKey(TipSelector.presetKey(20)));
    await tester.tap(find.byKey(TipSelector.presetKey(20)));
    final plus = find.byKey(PeopleStepper.incrementKey);
    await tester.ensureVisible(plus);
    await tester.tap(plus);
    await tester.tap(plus);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(ResultCard.copyKey));
    await tester.tap(find.byKey(ResultCard.copyKey));
    await tester.pump();

    // No symbol or thousands separator, so it pastes into payment apps.
    expect(copied, ['4800.00']);
    expect(find.text('Copied Rs 4,800.00'), findsOneWidget);

    // The confirmation goes away on its own after 2 seconds on screen.
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Copied Rs 4,800.00'), findsNothing);
  });

  testWidgets('nothing to copy while the bill is empty', (tester) async {
    await start(tester);

    final inkWell = tester.widget<InkWell>(find.byKey(ResultCard.copyKey));
    expect(inkWell.onTap, isNull);
    await tester.tap(find.byKey(ResultCard.copyKey));
    await tester.pump();
    expect(copied, isEmpty);
  });
}
