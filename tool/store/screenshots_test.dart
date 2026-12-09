// Renders raw Play Store screenshots of the real app UI.
//
//   flutter test tool/store/screenshots_test.dart
//
// Output: build/store/raw/*.png (1080x1920). tool/store/compose.py then adds
// captions and builds the icon and feature graphic.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tippora/app.dart';
import 'package:tippora/widgets/bill_input.dart';
import 'package:tippora/widgets/options_card.dart';
import 'package:tippora/widgets/people_stepper.dart';
import 'package:tippora/widgets/tip_selector.dart';

const _logicalSize = Size(360, 640);
const _pixelRatio = 3.0; // -> 1080x1920
final _boundary = GlobalKey();
var _currentRatio = _pixelRatio;

Future<void> _loadFonts() async {
  final sdk = File(Platform.resolvedExecutable)
      .parent
      .parent
      .parent
      .parent
      .path;
  final dir = '$sdk/artifacts/material_fonts';
  Future<ByteData> bytes(String f) async =>
      ByteData.sublistView(await File('$dir/$f').readAsBytes());

  // Widgets whose TextStyle sets no fontFamily fall back to the test engine's
  // placeholder font (FlutterTest) here; on a device they use Roboto. Register
  // Roboto under both names so the screenshots match the device.
  for (final family in ['Roboto', 'FlutterTest', 'Ahem']) {
    final loader = FontLoader(family);
    for (final f in [
      'roboto-regular.ttf',
      'roboto-medium.ttf',
      'roboto-bold.ttf',
      'roboto-black.ttf',
      'roboto-light.ttf',
    ]) {
      loader.addFont(bytes(f));
    }
    await loader.load();
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(bytes('materialicons-regular.otf'))).load();
}

Future<void> _capture(WidgetTester tester, String name) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  final boundary =
      _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _currentRatio);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/store/raw/$name.png')..createSync(recursive: true);
    file.writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> _start(
  WidgetTester tester,
  Brightness brightness, {
  Size size = _logicalSize,
  double ratio = _pixelRatio,
}) async {
  _currentRatio = ratio;
  tester.view.physicalSize = size * ratio;
  tester.view.devicePixelRatio = ratio;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

  await tester.pumpWidget(
    RepaintBoundary(
      key: _boundary,
      child: const TipporaApp(splashDuration: Duration.zero),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _fillBill(WidgetTester tester) async {
  await tester.enterText(find.byKey(BillInput.fieldKey), '2450');
  await tester.ensureVisible(find.byKey(TipSelector.presetKey(18)));
  await tester.tap(find.byKey(TipSelector.presetKey(18)));
  for (var i = 0; i < 3; i++) {
    await tester.ensureVisible(find.byKey(PeopleStepper.incrementKey));
    await tester.tap(find.byKey(PeopleStepper.incrementKey));
  }
  await tester.pumpAndSettle();
}

Future<void> _scrollToTop(WidgetTester tester) async {
  await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 3000));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('01 result light', (tester) async {
    await _start(tester, Brightness.light);
    await _fillBill(tester);
    await _scrollToTop(tester);
    await _capture(tester, '01_result_light');
  });

  testWidgets('02 custom tip light', (tester) async {
    await _start(tester, Brightness.light);
    await _fillBill(tester);
    await tester.ensureVisible(find.byKey(TipSelector.customKey));
    await tester.tap(find.byKey(TipSelector.customKey));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(Slider));
    await tester.pumpAndSettle();
    // Bring the whole tip card (both chip rows) into view.
    await Scrollable.ensureVisible(
      tester.element(find.byKey(TipSelector.presetKey(0))),
      alignment: 0.12,
    );
    await tester.pumpAndSettle();
    await _capture(tester, '02_custom_tip_light');
  });

  testWidgets('03 result dark', (tester) async {
    await _start(tester, Brightness.dark);
    await _fillBill(tester);
    await tester.ensureVisible(find.byKey(OptionsCard.roundUpKey));
    await tester.tap(find.byKey(OptionsCard.roundUpKey));
    await _scrollToTop(tester);
    await _capture(tester, '03_result_dark');
  });

  testWidgets('04 currency picker dark', (tester) async {
    await _start(tester, Brightness.dark);
    await _fillBill(tester);
    await tester.ensureVisible(find.byKey(OptionsCard.currencyKey));
    await tester.tap(find.byKey(OptionsCard.currencyKey));
    await tester.pumpAndSettle();
    await _capture(tester, '04_currency_dark');
  });

  // Foldable screenshots, uncaptioned, at Play's foldable sizes.
  // Play requires 1:1 unfolded, 4:3 unfolded and 10:16 folded.
  // tool/store/compose.py checks them and copies them to store/android/foldable/.
  group('foldable', () {
    testWidgets('01 unfolded 1x1 light', (tester) async {
      await _start(
        tester,
        Brightness.light,
        size: const Size(920, 920),
        ratio: 2,
      ); // 1840x1840
      await _fillBill(tester);
      await _scrollToTop(tester);
      await _capture(tester, 'foldable/01_unfolded_1x1_result');
    });

    testWidgets('02 unfolded 4x3 dark', (tester) async {
      await _start(
        tester,
        Brightness.dark,
        size: const Size(1104, 828),
        ratio: 2,
      ); // 2208x1656
      await _fillBill(tester);
      await tester.ensureVisible(find.byKey(OptionsCard.roundUpKey));
      await tester.tap(find.byKey(OptionsCard.roundUpKey));
      await _scrollToTop(tester);
      await _capture(tester, 'foldable/02_unfolded_4x3_result_dark');
    });

    testWidgets('03 folded 10x16 light', (tester) async {
      await _start(
        tester,
        Brightness.light,
        size: const Size(360, 576),
        ratio: 3,
      ); // 1080x1728
      await _fillBill(tester);
      await _scrollToTop(tester);
      await _capture(tester, 'foldable/03_folded_10x16_result');
    });

    testWidgets('04 unfolded 3x4 custom tip', (tester) async {
      await _start(
        tester,
        Brightness.light,
        size: const Size(828, 1104),
        ratio: 2,
      ); // 1656x2208
      await _fillBill(tester);
      await tester.ensureVisible(find.byKey(TipSelector.customKey));
      await tester.tap(find.byKey(TipSelector.customKey));
      await tester.pumpAndSettle();
      await Scrollable.ensureVisible(
        tester.element(find.byKey(TipSelector.presetKey(0))),
        alignment: 0.1,
      );
      await _capture(tester, 'foldable/04_unfolded_3x4_custom_tip');
    });
  });
}
