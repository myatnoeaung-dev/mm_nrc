import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

/// Pumps [child] under a MaterialApp and returns the style resolved inside.
Future<MmNrcStyle> _style(
  WidgetTester tester, {
  ThemeData? theme,
  MmNrcThemeData? local,
  Widget Function(Widget child)? wrap,
}) async {
  late MmNrcStyle style;
  final probe = Builder(
    builder: (context) {
      style = MmNrcStyle.of(context, local);
      return const SizedBox();
    },
  );
  await tester.pumpWidget(
    MaterialApp(theme: theme, home: wrap == null ? probe : wrap(probe)),
  );
  return style;
}

/// Overrides the app locale to Burmese (`my`) for [child].
Widget _myanmarLocale(Widget child) => Builder(
  builder: (context) => Localizations.override(
    context: context,
    locale: const Locale('my'),
    child: child,
  ),
);

void main() {
  group('MmNrcPlatform.resolve', () {
    test('auto picks Cupertino on iOS and macOS only', () {
      final expected = {
        TargetPlatform.android: MmNrcPlatform.material,
        TargetPlatform.fuchsia: MmNrcPlatform.material,
        TargetPlatform.linux: MmNrcPlatform.material,
        TargetPlatform.windows: MmNrcPlatform.material,
        TargetPlatform.iOS: MmNrcPlatform.cupertino,
        TargetPlatform.macOS: MmNrcPlatform.cupertino,
      };
      expected.forEach((platform, style) {
        expect(
          MmNrcPlatform.auto.resolve(platform),
          style,
          reason: '$platform',
        );
      });
    });

    test('explicit values are never changed', () {
      for (final p in TargetPlatform.values) {
        expect(MmNrcPlatform.material.resolve(p), MmNrcPlatform.material);
        expect(MmNrcPlatform.cupertino.resolve(p), MmNrcPlatform.cupertino);
      }
    });
  });

  group('platform detection in widgets', () {
    testWidgets('follows the target platform', (tester) async {
      final style = await _style(tester);
      final platform = debugDefaultTargetPlatformOverride!;
      expect(
        style.platform,
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS
            ? MmNrcPlatform.cupertino
            : MmNrcPlatform.material,
      );
    }, variant: TargetPlatformVariant.all());

    testWidgets('follows ThemeData.platform', (tester) async {
      final style = await _style(
        tester,
        theme: ThemeData(platform: TargetPlatform.iOS),
      );
      expect(style.isCupertino, isTrue);
    });

    testWidgets('MmNrcTheme.platform overrides detection', (tester) async {
      final style = await _style(
        tester,
        wrap: (child) =>
            MmNrcTheme(platform: MmNrcPlatform.material, child: child),
      );
      expect(style.platform, MmNrcPlatform.material);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('local platform beats MmNrcTheme', (tester) async {
      final style = await _style(
        tester,
        local: const MmNrcThemeData(platform: MmNrcPlatform.cupertino),
        wrap: (child) =>
            MmNrcTheme(platform: MmNrcPlatform.material, child: child),
      );
      expect(style.platform, MmNrcPlatform.cupertino);
    });
  });

  group('Material theme inheritance', () {
    testWidgets('inherits ColorScheme, TextTheme and density', (tester) async {
      final theme = ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        visualDensity: VisualDensity.compact,
        platform: TargetPlatform.android,
      );
      final style = await _style(tester, theme: theme);
      expect(style.platform, MmNrcPlatform.material);
      expect(style.primaryColor, theme.colorScheme.primary);
      expect(style.errorColor, theme.colorScheme.error);
      expect(style.borderColor, theme.colorScheme.outline);
      // Material 3 bodyLarge, after MaterialApp applies typography geometry.
      expect(style.textStyle.fontSize, 16);
      expect(style.textStyle.color, theme.colorScheme.onSurface);
      expect(style.density, VisualDensity.compact);
      expect(style.borderRadius, BorderRadius.circular(4));
      expect(style.filled, isFalse);
    });

    testWidgets('inherits InputDecorationTheme shape and fill', (tester) async {
      final style = await _style(
        tester,
        theme: ThemeData(
          platform: TargetPlatform.android,
          inputDecorationTheme: const InputDecorationTheme(
            filled: true,
            fillColor: Colors.amber,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
          ),
        ),
      );
      expect(style.filled, isTrue);
      expect(style.fillColor, Colors.amber);
      expect(style.borderRadius, BorderRadius.circular(20));
    });

    testWidgets('dark mode uses the dark ColorScheme', (tester) async {
      final dark = ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        platform: TargetPlatform.android,
      );
      final style = await _style(tester, theme: dark);
      expect(style.brightness, Brightness.dark);
      expect(style.primaryColor, dark.colorScheme.primary);
      expect(style.backgroundColor, dark.colorScheme.surface);
      expect(style.textStyle.color, dark.colorScheme.onSurface);
    });
  });

  group('Cupertino theme inheritance', () {
    testWidgets('inherits CupertinoTheme primary color and text', (
      tester,
    ) async {
      late MmNrcStyle style;
      await tester.pumpWidget(
        CupertinoApp(
          theme: const CupertinoThemeData(primaryColor: Colors.orange),
          home: MmNrcTheme(
            platform: MmNrcPlatform.cupertino,
            child: Builder(
              builder: (context) {
                style = MmNrcStyle.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(style.primaryColor, Colors.orange);
      expect(style.borderRadius, BorderRadius.circular(8));
      expect(style.brightness, Brightness.light);
    });

    testWidgets('Cupertino inside MaterialApp follows the Material seed', (
      tester,
    ) async {
      final theme = ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        platform: TargetPlatform.iOS,
      );
      final style = await _style(tester, theme: theme);
      expect(style.isCupertino, isTrue);
      expect(style.primaryColor, theme.colorScheme.primary);
    });

    testWidgets('dark Cupertino resolves dynamic system colors', (
      tester,
    ) async {
      late MmNrcStyle style;
      await tester.pumpWidget(
        CupertinoApp(
          theme: const CupertinoThemeData(brightness: Brightness.dark),
          home: MmNrcTheme(
            platform: MmNrcPlatform.cupertino,
            child: Builder(
              builder: (context) {
                style = MmNrcStyle.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(style.brightness, Brightness.dark);
      expect(
        style.foregroundColor.toARGB32(),
        CupertinoColors.label.darkColor.toARGB32(),
      );
    });
  });

  group('customization levels', () {
    final indigo = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      platform: TargetPlatform.android,
    );

    testWidgets('ThemeData extension overrides app defaults', (tester) async {
      final style = await _style(
        tester,
        theme: indigo.copyWith(
          extensions: const [
            MmNrcThemeData(borderRadius: 16, primaryColor: Colors.green),
          ],
        ),
      );
      expect(style.borderRadius, BorderRadius.circular(16));
      expect(style.primaryColor, Colors.green);
    });

    testWidgets('MmNrcTheme overrides the extension, field by field', (
      tester,
    ) async {
      final style = await _style(
        tester,
        theme: indigo.copyWith(
          extensions: const [
            MmNrcThemeData(borderRadius: 16, primaryColor: Colors.green),
          ],
        ),
        wrap: (child) => MmNrcTheme(
          data: const MmNrcThemeData(borderRadius: 12, spacing: 20),
          child: child,
        ),
      );
      expect(style.borderRadius, BorderRadius.circular(12));
      expect(style.spacing, 20);
      expect(style.primaryColor, Colors.green);
    });

    testWidgets('local data overrides MmNrcTheme, field by field', (
      tester,
    ) async {
      final style = await _style(
        tester,
        theme: indigo,
        local: const MmNrcThemeData(
          primaryColor: Colors.red,
          textStyle: TextStyle(fontWeight: FontWeight.bold),
        ),
        wrap: (child) => MmNrcTheme(
          data: const MmNrcThemeData(
            primaryColor: Colors.blue,
            borderRadius: 12,
            textStyle: TextStyle(fontSize: 30),
          ),
          child: child,
        ),
      );
      expect(style.primaryColor, Colors.red);
      expect(style.borderRadius, BorderRadius.circular(12));
      // Partial text styles merge through every level.
      expect(style.textStyle.fontSize, 30);
      expect(style.textStyle.fontWeight, FontWeight.bold);
      expect(style.textStyle.color, indigo.colorScheme.onSurface);
    });

    testWidgets('customization never changes the app Theme', (tester) async {
      late ThemeData seen;
      await _style(
        tester,
        theme: indigo,
        wrap: (child) => MmNrcTheme(
          data: const MmNrcThemeData(primaryColor: Colors.red),
          child: Builder(
            builder: (context) {
              seen = Theme.of(context);
              return child;
            },
          ),
        ),
      );
      expect(seen.colorScheme.primary, indigo.colorScheme.primary);
    });

    testWidgets('nested MmNrcTheme replaces, MmNrcTheme.merge merges', (
      tester,
    ) async {
      final replaced = await _style(
        tester,
        theme: indigo,
        wrap: (child) => MmNrcTheme(
          data: const MmNrcThemeData(borderRadius: 12),
          child: MmNrcTheme(
            data: const MmNrcThemeData(spacing: 4),
            child: child,
          ),
        ),
      );
      expect(replaced.borderRadius, BorderRadius.circular(4));
      expect(replaced.spacing, 4);

      final merged = await _style(
        tester,
        theme: indigo,
        wrap: (child) => MmNrcTheme(
          data: const MmNrcThemeData(borderRadius: 12),
          child: MmNrcTheme.merge(
            data: const MmNrcThemeData(spacing: 4),
            child: child,
          ),
        ),
      );
      expect(merged.borderRadius, BorderRadius.circular(12));
      expect(merged.spacing, 4);
    });

    testWidgets('MmNrcTheme reaches dialogs opened below it', (tester) async {
      MmNrcStyle? inDialog;
      await tester.pumpWidget(
        MaterialApp(
          theme: indigo,
          home: MmNrcTheme(
            data: const MmNrcThemeData(borderRadius: 24),
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) {
                    inDialog = MmNrcStyle.of(context);
                    return const SizedBox();
                  },
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(inDialog?.borderRadius, BorderRadius.circular(24));
    });
  });

  group('locale', () {
    testWidgets('defaults to English', (tester) async {
      expect((await _style(tester)).locale, MmNrcLocale.english);
    });

    testWidgets('follows an app locale of my', (tester) async {
      final style = await _style(tester, wrap: _myanmarLocale);
      expect(style.locale, MmNrcLocale.myanmar);
    });

    testWidgets('explicit locale wins over the app locale', (tester) async {
      final style = await _style(
        tester,
        wrap: (child) => _myanmarLocale(
          MmNrcTheme(locale: MmNrcLocale.english, child: child),
        ),
      );
      expect(style.locale, MmNrcLocale.english);
    });
  });

  group('MmNrcThemeData', () {
    const a = MmNrcThemeData(
      borderRadius: 0,
      primaryColor: Color(0xFF000000),
      filled: false,
      textStyle: TextStyle(fontSize: 10),
    );
    const b = MmNrcThemeData(
      borderRadius: 10,
      primaryColor: Color(0xFFFFFFFF),
      filled: true,
      textStyle: TextStyle(fontSize: 20),
    );

    test('copyWith keeps unset fields', () {
      final c = a.copyWith(spacing: 8);
      expect(c.spacing, 8);
      expect(c.borderRadius, 0);
      expect(c, isNot(a));
      expect(a.copyWith(), a);
    });

    test('merge applies non-null fields and merges text styles', () {
      final m = a.merge(
        const MmNrcThemeData(
          spacing: 8,
          textStyle: TextStyle(fontWeight: FontWeight.w700),
        ),
      );
      expect(m.spacing, 8);
      expect(m.borderRadius, 0);
      expect(m.textStyle?.fontSize, 10);
      expect(m.textStyle?.fontWeight, FontWeight.w700);
      expect(a.merge(null), a);
    });

    test('lerp interpolates numbers and colors, switches flags', () {
      final mid = a.lerp(b, 0.5);
      expect(mid.borderRadius, 5);
      expect(mid.primaryColor, Color.lerp(a.primaryColor, b.primaryColor, .5));
      expect(mid.textStyle?.fontSize, 15);
      expect(a.lerp(b, 0.4).filled, isFalse);
      expect(a.lerp(b, 0.6).filled, isTrue);
      expect(a.lerp(null, 0.5), a);
    });

    test('equality and hashCode', () {
      const same = MmNrcThemeData(
        borderRadius: 0,
        primaryColor: Color(0xFF000000),
        filled: false,
        textStyle: TextStyle(fontSize: 10),
      );
      expect(same, a);
      expect(same.hashCode, a.hashCode);
      expect(a, isNot(b));
    });
  });
}
