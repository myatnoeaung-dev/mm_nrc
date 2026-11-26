import 'package:flutter/material.dart';

import '../../core/mm_nrc_locale.dart';
import 'mm_nrc_platform.dart';
import 'mm_nrc_theme_data.dart';

/// Applies [MmNrcThemeData] to the NRC widgets below it.
///
/// ```dart
/// MmNrcTheme(
///   platform: MmNrcPlatform.cupertino,
///   data: const MmNrcThemeData(borderRadius: 12, spacing: 12),
///   child: MyApp(),
/// )
/// ```
///
/// [platform] and [locale] are shortcuts that override the same fields in
/// [data]. The theme follows routes such as dialogs and bottom sheets
/// opened from below it.
///
/// A nested [MmNrcTheme] replaces the outer one; use [MmNrcTheme.merge] to
/// change only some fields.
class MmNrcTheme extends InheritedTheme {
  /// Applies [data], [platform] and [locale] to NRC widgets in [child].
  const MmNrcTheme({
    super.key,
    this.data,
    this.platform,
    this.locale,
    required super.child,
  });

  /// The customization to apply.
  final MmNrcThemeData? data;

  /// Overrides [MmNrcThemeData.platform].
  final MmNrcPlatform? platform;

  /// Overrides [MmNrcThemeData.locale].
  final MmNrcLocale? locale;

  /// [data] with [platform] and [locale] applied.
  MmNrcThemeData get effectiveData => (data ?? const MmNrcThemeData()).copyWith(
    platform: platform,
    locale: locale,
  );

  /// Merges [data], [platform] and [locale] onto the nearest enclosing
  /// [MmNrcTheme], so unset fields keep their outer values.
  static Widget merge({
    Key? key,
    MmNrcThemeData? data,
    MmNrcPlatform? platform,
    MmNrcLocale? locale,
    required Widget child,
  }) {
    return Builder(
      key: key,
      builder: (context) {
        final outer = _nearest(context) ?? const MmNrcThemeData();
        return MmNrcTheme(
          data: outer.merge(data),
          platform: platform,
          locale: locale,
          child: child,
        );
      },
    );
  }

  static MmNrcThemeData? _nearest(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MmNrcTheme>()?.effectiveData;

  /// The NRC customization in effect at [context], before platform defaults
  /// are applied.
  ///
  /// Combines the `MmNrcThemeData` theme extension of `Theme.of(context)`
  /// (if any) with the nearest [MmNrcTheme] widget, the widget winning.
  /// Fields left `null` are filled in by `MmNrcStyle.of`.
  static MmNrcThemeData of(BuildContext context) {
    final extension = Theme.of(context).extension<MmNrcThemeData>();
    return (extension ?? const MmNrcThemeData()).merge(_nearest(context));
  }

  @override
  Widget wrap(BuildContext context, Widget child) =>
      MmNrcTheme(data: data, platform: platform, locale: locale, child: child);

  @override
  bool updateShouldNotify(MmNrcTheme oldWidget) =>
      data != oldWidget.data ||
      platform != oldWidget.platform ||
      locale != oldWidget.locale;
}
