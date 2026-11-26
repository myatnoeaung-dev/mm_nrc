import 'package:flutter/material.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

/// Everything the customization panel controls.
@immutable
class ShowcaseSettings {
  const ShowcaseSettings({
    this.platform = MmNrcPlatform.auto,
    this.compare = false,
    this.themeMode = ThemeMode.light,
    this.locale = MmNrcLocale.english,
    this.seedColor = Colors.indigo,
    this.borderRadius = 12,
    this.filled = false,
    this.labelPlacement = MmNrcLabelPlacement.auto,
    this.density = VisualDensity.standard,
    this.showErrors = false,
    this.enabled = true,
    this.readOnly = false,
  });

  /// Seed colors offered in the panel.
  static const seeds = <String, Color>{
    'Indigo': Colors.indigo,
    'Teal': Colors.teal,
    'Deep orange': Colors.deepOrange,
    'Pink': Colors.pink,
    'Green': Colors.green,
  };

  /// Densities offered in the panel.
  static const densities = <String, VisualDensity>{
    'Compact': VisualDensity.compact,
    'Standard': VisualDensity.standard,
    'Comfortable': VisualDensity.comfortable,
  };

  final MmNrcPlatform platform;

  /// Show Material and Cupertino previews side by side.
  final bool compare;
  final ThemeMode themeMode;
  final MmNrcLocale locale;
  final Color seedColor;
  final double borderRadius;
  final bool filled;
  final MmNrcLabelPlacement labelPlacement;
  final VisualDensity density;
  final bool showErrors;
  final bool enabled;
  final bool readOnly;

  /// The NRC theme applied around the previews.
  MmNrcThemeData get nrcTheme => MmNrcThemeData(
    borderRadius: borderRadius,
    filled: filled,
    density: density,
    labelPlacement: labelPlacement,
  );

  ThemeData theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    ),
    visualDensity: density,
  );

  ShowcaseSettings copyWith({
    MmNrcPlatform? platform,
    bool? compare,
    ThemeMode? themeMode,
    MmNrcLocale? locale,
    Color? seedColor,
    double? borderRadius,
    bool? filled,
    MmNrcLabelPlacement? labelPlacement,
    VisualDensity? density,
    bool? showErrors,
    bool? enabled,
    bool? readOnly,
  }) {
    return ShowcaseSettings(
      platform: platform ?? this.platform,
      compare: compare ?? this.compare,
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      seedColor: seedColor ?? this.seedColor,
      borderRadius: borderRadius ?? this.borderRadius,
      filled: filled ?? this.filled,
      labelPlacement: labelPlacement ?? this.labelPlacement,
      density: density ?? this.density,
      showErrors: showErrors ?? this.showErrors,
      enabled: enabled ?? this.enabled,
      readOnly: readOnly ?? this.readOnly,
    );
  }

  /// Dart code reproducing the current theme setup.
  String get themeCode {
    // 'Deep orange' -> 'deepOrange', matching the Colors constant.
    final words = seeds.entries
        .firstWhere((e) => e.value == seedColor)
        .key
        .toLowerCase()
        .split(' ');
    final seedName =
        words.first +
        words.skip(1).map((w) => w[0].toUpperCase() + w.substring(1)).join();
    final densityName = densities.entries
        .firstWhere((e) => e.value == density)
        .key
        .toLowerCase();
    return '''
MaterialApp(
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.$seedName),
  ),
  themeMode: ThemeMode.${themeMode.name},
  home: MmNrcTheme(
    platform: MmNrcPlatform.${platform.name},
    locale: MmNrcLocale.${locale.name},
    data: const MmNrcThemeData(
      borderRadius: ${borderRadius.round()},
      filled: $filled,
      density: VisualDensity.$densityName,
      labelPlacement: MmNrcLabelPlacement.${labelPlacement.name},
    ),
    child: const MyHomePage(),
  ),
)''';
  }
}
