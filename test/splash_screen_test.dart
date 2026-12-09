import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tippora/app.dart';
import 'package:tippora/screens/home_screen.dart';
import 'package:tippora/screens/splash_screen.dart';

void main() {
  testWidgets('splash shows for 3 seconds, then the calculator', (
    tester,
  ) async {
    await tester.pumpWidget(const TipporaApp());

    expect(find.byKey(SplashScreen.splashKey), findsOneWidget);
    expect(find.text('Tippora'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    // Still on the splash just before the 3 seconds are up.
    await tester.pump(const Duration(milliseconds: 2900));
    expect(find.byKey(SplashScreen.splashKey), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    // After 3 seconds it fades over to the calculator and is removed.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byKey(SplashScreen.splashKey), findsNothing);

    // Back does not return to the splash.
    expect(find.byType(BackButton), findsNothing);
  });

  for (final size in const [Size(320, 568), Size(1024, 1366)]) {
    for (final brightness in Brightness.values) {
      testWidgets('splash lays out without overflow at $size, $brightness', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

        await tester.pumpWidget(const TipporaApp());
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        // Let it finish so no animation is left running.
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
      });
    }
  }
}
