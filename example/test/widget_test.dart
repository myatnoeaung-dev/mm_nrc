import 'package:example/main.dart';
import 'package:example/demos.dart';
import 'package:example/showcase_settings.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

Future<void> pumpShowcase(WidgetTester tester, Size size) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ShowcaseApp());
  await tester.pumpAndSettle();
}

const desktop = Size(1440, 900);
const phone = Size(400, 860);

void main() {
  test('theme setup code reflects the settings', () {
    const settings = ShowcaseSettings(
      platform: MmNrcPlatform.cupertino,
      locale: MmNrcLocale.myanmar,
      seedColor: Colors.deepOrange,
      borderRadius: 16,
      filled: true,
      density: VisualDensity.compact,
      themeMode: ThemeMode.dark,
      labelPlacement: MmNrcLabelPlacement.above,
    );
    final code = settings.themeCode;
    for (final part in [
      'MmNrcPlatform.cupertino',
      'MmNrcLocale.myanmar',
      'Colors.deepOrange',
      'borderRadius: 16',
      'filled: true',
      'VisualDensity.compact',
      'ThemeMode.dark',
      'MmNrcLabelPlacement.above',
    ]) {
      expect(code, contains(part));
    }
  });

  testWidgets('desktop shows catalog, preview and controls together', (
    tester,
  ) async {
    await pumpShowcase(tester, desktop);
    expect(find.text('NRC picker'), findsOneWidget); // catalog
    expect(find.byType(MmNrcFormField), findsOneWidget); // preview
    expect(find.text('Corner radius'), findsOneWidget); // controls
    expect(find.byTooltip('Customize'), findsNothing);
  });

  testWidgets('catalog switches demos and the picker opens a dialog', (
    tester,
  ) async {
    await pumpShowcase(tester, desktop);
    await tester.tap(find.text('NRC picker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open NRC picker'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('platform control switches the preview to Cupertino', (
    tester,
  ) async {
    await pumpShowcase(tester, desktop);
    expect(find.byType(CupertinoTextField), findsNothing);
    await tester.tap(find.text('Cupertino'));
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoTextField), findsOneWidget);
    expect(find.byType(DropdownMenu<int>), findsNothing);
  });

  testWidgets('compare mode renders both design languages', (tester) async {
    await pumpShowcase(tester, desktop);
    await tester.tap(find.text('Compare side by side'));
    await tester.pumpAndSettle();
    expect(find.byType(MmNrcFormField), findsNWidgets(2));
    expect(find.byType(CupertinoTextField), findsOneWidget);
    expect(find.byType(DropdownMenu<int>), findsWidgets);
  });

  testWidgets('language and dark mode controls', (tester) async {
    await pumpShowcase(tester, desktop);
    await tester.tap(find.text('မြန်မာ'));
    await tester.pumpAndSettle();
    expect(find.text('မြို့နယ်'), findsWidgets);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(MmNrcFormField));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('phone moves catalog and controls into drawers', (tester) async {
    await pumpShowcase(tester, phone);
    expect(find.text('Corner radius'), findsNothing);
    expect(find.text('NRC picker'), findsNothing);
    await tester.tap(find.byTooltip('Customize'));
    await tester.pumpAndSettle();
    expect(find.text('Corner radius'), findsOneWidget);
    await tester.tapAt(const Offset(20, 400)); // close the end drawer
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NRC card'));
    await tester.pumpAndSettle();
    expect(find.byType(MmNrcCard), findsOneWidget);
  });

  // Renders every demo at several widths, in both design languages and with
  // the error, disabled and read-only states. Overflows and other build
  // errors fail the test.
  for (final width in [360.0, 800.0, 1280.0]) {
    for (final platform in [MmNrcPlatform.material, MmNrcPlatform.cupertino]) {
      for (final variant in ['default', 'errors', 'disabled', 'readOnly']) {
        testWidgets('all demos render: $width px, ${platform.name}, $variant', (
          tester,
        ) async {
          tester.view
            ..physicalSize = Size(width, 900)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final settings = ShowcaseSettings(
            platform: platform,
            showErrors: variant == 'errors',
            enabled: variant != 'disabled',
            readOnly: variant == 'readOnly',
          );
          for (final demo in demos) {
            await tester.pumpWidget(
              MaterialApp(
                home: MmNrcTheme(
                  platform: platform,
                  data: settings.nrcTheme,
                  child: Scaffold(
                    body: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: demo.builder(settings),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: demo.title);
          }
        });
      }
    }
  }
}
