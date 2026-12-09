import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tippora/app.dart';
import 'package:tippora/widgets/bill_input.dart';
import 'package:tippora/widgets/options_card.dart';
import 'package:tippora/widgets/tip_selector.dart';

void main() {
  for (final size in const [Size(320, 568), Size(1024, 1366)]) {
    for (final brightness in Brightness.values) {
      testWidgets('lays out without overflow at $size, $brightness', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

        await tester.pumpWidget(
          const TipporaApp(splashDuration: Duration.zero),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byKey(BillInput.fieldKey), '987654.32');
        await tester.ensureVisible(find.byKey(TipSelector.customKey));
        await tester.tap(find.byKey(TipSelector.customKey));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(OptionsCard.roundUpKey));
        await tester.tap(find.byKey(OptionsCard.roundUpKey));
        await tester.pumpAndSettle();

        expect(find.textContaining('each from rounding up'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
