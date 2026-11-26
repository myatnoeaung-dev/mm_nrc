// Renders the README / pub.dev screenshots into ../../doc/screenshots/.
//
// Not part of the normal test run. Regenerate with:
//
//   cd example
//   flutter test screenshots --update-goldens
//
// Latin text uses Roboto from the Flutter SDK cache. Myanmar text needs a
// Myanmar font: set MM_FONT to a .ttf path, otherwise the Windows
// "Myanmar Text" font is used if present. iOS system fonts are not
// available, so Cupertino screenshots use Roboto too.

import 'dart:io';

import 'package:example/main.dart';
import 'package:example/showcase_settings.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

const _latin = 'ShotRoboto';
const _myanmar = 'ShotMyanmar';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (!file.existsSync()) throw StateError('Font not found: $path');
    loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

String _packageRoot(String package) {
  final config = File('.dart_tool/package_config.json').readAsStringSync();
  final match = RegExp(
    '"name": "$package",\\s*"rootUri": "([^"]+)"',
  ).firstMatch(config);
  return Uri.parse(match!.group(1)!).toFilePath();
}

Future<void> _loadFonts() async {
  final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
  final material = '$flutterRoot/bin/cache/artifacts/material_fonts';
  await _loadFont(_latin, [
    '$material/roboto-regular.ttf',
    '$material/roboto-medium.ttf',
    '$material/roboto-bold.ttf',
  ]);
  await _loadFont('MaterialIcons', ['$material/materialicons-regular.otf']);
  await _loadFont('packages/cupertino_icons/CupertinoIcons', [
    '${_packageRoot('cupertino_icons')}/assets/CupertinoIcons.ttf',
  ]);
  final myanmar =
      Platform.environment['MM_FONT'] ?? r'C:\Windows\Fonts\mmrtext.ttf';
  await _loadFont(_myanmar, [myanmar]);
  // CodeBlock asks for 'monospace'.
  final mono =
      Platform.environment['MONO_FONT'] ?? r'C:\Windows\Fonts\consola.ttf';
  await _loadFont('monospace', [mono]);
}

/// Swaps the theme fonts for the loaded ones, for Material and Cupertino.
ThemeData _withFonts(ThemeData theme) {
  const fallback = [_myanmar];
  final cupertinoText = const CupertinoTextThemeData().textStyle.copyWith(
    fontFamily: _latin,
    fontFamilyFallback: fallback,
  );
  return theme.copyWith(
    textTheme: theme.textTheme.apply(
      fontFamily: _latin,
      fontFamilyFallback: fallback,
    ),
    cupertinoOverrideTheme: CupertinoThemeData(
      textTheme: CupertinoTextThemeData(
        textStyle: cupertinoText,
        actionTextStyle: cupertinoText,
        navTitleTextStyle: cupertinoText.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  Size size,
  ShowcaseSettings settings,
) async {
  tester.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  // Tests draw elevation as hard black outlines unless shadows are on.
  // _shot turns them off again: the test must end with the default value.
  debugDisableShadows = false;
  await tester.pumpWidget(
    ShowcaseApp(initialSettings: settings, themeOverride: _withFonts),
  );
  await tester.pumpAndSettle();
}

Future<void> _shot(String name) async {
  try {
    await expectLater(
      find.byType(ShowcaseApp),
      matchesGoldenFile('../../doc/screenshots/$name.png'),
    );
  } finally {
    debugDisableShadows = true;
  }
}

Future<void> _tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Fills the Material form field through its dropdowns.
Future<void> _fillMaterialForm(WidgetTester tester) async {
  Future<void> pick(int index, String item, [String search = '']) async {
    final menu = find.byType(DropdownMenu<int>).at(index);
    await _tapAndSettle(tester, menu);
    if (search.isNotEmpty) {
      await tester.enterText(
        find.descendant(of: menu, matching: find.byType(TextField)),
        search,
      );
      await tester.pumpAndSettle();
    }
    await _tapAndSettle(tester, find.text(item).hitTestable());
  }

  await pick(0, '1  Kachin');
  await pick(1, 'MAKANA  Myit Kyi Na', 'myit');
  await pick(2, 'N  နိုင်');
  await tester.enterText(
    find.descendant(
      of: find.byType(MmNrcInput),
      matching: find.byType(TextField),
    ),
    '123456',
  );
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);

  const desktop = Size(1440, 900);
  const phone = Size(400, 860);

  testWidgets('showcase_desktop', (tester) async {
    await _pump(tester, desktop, const ShowcaseSettings());
    await _fillMaterialForm(tester);
    await _shot('showcase_desktop');
  });

  testWidgets('compare_dark', (tester) async {
    await _pump(
      tester,
      desktop,
      const ShowcaseSettings(
        compare: true,
        themeMode: ThemeMode.dark,
        seedColor: Colors.teal,
      ),
    );
    await _tapAndSettle(tester, find.text('NRC card'));
    await _shot('compare_dark');
  });

  testWidgets('picker_myanmar', (tester) async {
    await _pump(
      tester,
      phone,
      const ShowcaseSettings(
        locale: MmNrcLocale.myanmar,
        seedColor: Colors.deepOrange,
        filled: true,
      ),
    );
    await _tapAndSettle(tester, find.byTooltip('Open navigation menu'));
    await _tapAndSettle(tester, find.text('NRC picker'));
    await _tapAndSettle(tester, find.text('Open NRC picker'));
    await _shot('picker_myanmar');
  });

  testWidgets('cupertino_phone', (tester) async {
    await _pump(
      tester,
      phone,
      const ShowcaseSettings(
        platform: MmNrcPlatform.cupertino,
        seedColor: Colors.pink,
      ),
    );
    Future<void> pick(String field, String search, String item) async {
      await _tapAndSettle(tester, find.text(field));
      if (search.isNotEmpty) {
        await tester.enterText(find.byType(CupertinoSearchTextField), search);
        await tester.pumpAndSettle();
      }
      await _tapAndSettle(tester, find.text(item));
    }

    await pick('State/Region', 'yangon', '12  Yangon');
    await pick('Township', 'hlaing', 'LAMANA  Hlaing');
    await pick('Type', '', 'N  နိုင်');
    await tester.enterText(find.byType(CupertinoTextField), '123456');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await _shot('cupertino_phone');
  });
}
