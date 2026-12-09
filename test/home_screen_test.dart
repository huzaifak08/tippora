import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tippora/app.dart';
import 'package:tippora/widgets/bill_input.dart';
import 'package:tippora/widgets/people_stepper.dart';
import 'package:tippora/widgets/result_card.dart';
import 'package:tippora/widgets/tip_selector.dart';

void main() {
  testWidgets('enter bill, pick tip, change people updates per person', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const TipporaApp(splashDuration: Duration.zero));
    await tester.pumpAndSettle();

    String perPerson() {
      final text = tester.widget<Text>(
        find.descendant(
          of: find.byKey(ResultCard.perPersonKey),
          matching: find.byType(Text),
        ),
      );
      return text.data!;
    }

    // Default state: empty bill.
    expect(perPerson(), 'Rs 0.00');

    // Enter a bill of 1,200.
    await tester.enterText(find.byKey(BillInput.fieldKey), '1200');
    await tester.pumpAndSettle();

    // Pick 20% tip.
    await tester.ensureVisible(find.byKey(TipSelector.presetKey(20)));
    await tester.tap(find.byKey(TipSelector.presetKey(20)));
    await tester.pumpAndSettle();
    expect(perPerson(), 'Rs 1,440.00');

    // Split between 3 people.
    final plus = find.byKey(PeopleStepper.incrementKey);
    await tester.ensureVisible(plus);
    await tester.tap(plus);
    await tester.tap(plus);
    await tester.pumpAndSettle();

    // 1200 + 20% = 1440 / 3 = 480
    expect(perPerson(), 'Rs 480.00');

    // Minus is disabled again only at 1.
    final minus = find.byKey(PeopleStepper.decrementKey);
    await tester.tap(minus);
    await tester.tap(minus);
    await tester.pumpAndSettle();
    expect(perPerson(), 'Rs 1,440.00');
    final minusButton = tester.widget<IconButton>(
      find.descendant(of: minus, matching: find.byType(IconButton)),
    );
    expect(minusButton.onPressed, isNull);
  });
}
