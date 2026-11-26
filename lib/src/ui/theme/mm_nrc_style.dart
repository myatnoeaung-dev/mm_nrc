import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/mm_nrc_locale.dart';
import 'mm_nrc_label_placement.dart';
import 'mm_nrc_platform.dart';
import 'mm_nrc_theme.dart';
import 'mm_nrc_theme_data.dart';

/// Fully resolved styling for NRC widgets at a given [BuildContext].
///
/// Every value is concrete. Each comes from the first source that sets it:
///
/// 1. The widget's own `theme` parameter (the `local` argument of [of]).
/// 2. The nearest [MmNrcTheme].
/// 3. An [MmNrcThemeData] extension on `ThemeData`.
/// 4. The app theme: `ThemeData` (`colorScheme`, `textTheme`,
///    `inputDecorationTheme`, `visualDensity`) for Material, or
///    `CupertinoTheme` (primary color, text theme, brightness) and iOS system
///    colors for Cupertino.
///
/// Custom builders receive this object so they can match the built-in
/// widgets.
@immutable
class MmNrcStyle {
  /// Creates a resolved style. Usually obtained with [of] instead.
  const MmNrcStyle({
    required this.platform,
    required this.locale,
    required this.labelPlacement,
    required this.brightness,
    required this.primaryColor,
    required this.errorColor,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.fillColor,
    required this.borderColor,
    required this.disabledColor,
    required this.borderRadius,
    required this.spacing,
    required this.filled,
    required this.density,
    required this.textStyle,
    required this.labelStyle,
    required this.hintStyle,
    required this.itemTextStyle,
    required this.errorStyle,
  });

  /// Default corner radius for Material fields (Material 3 outlined field).
  static const double defaultMaterialRadius = 4;

  /// Default corner radius for Cupertino fields.
  static const double defaultCupertinoRadius = 8;

  /// Default gap between parts of composite widgets.
  static const double defaultSpacing = 12;

  /// Resolves the style at [context], with [local] taking precedence over
  /// every inherited source.
  static MmNrcStyle of(BuildContext context, [MmNrcThemeData? local]) {
    final data = MmNrcTheme.of(context).merge(local);
    final theme = Theme.of(context);
    final platform = (data.platform ?? MmNrcPlatform.auto).resolve(
      theme.platform,
    );
    final locale = data.locale ?? _localeOf(context);
    final style = platform == MmNrcPlatform.cupertino
        ? _cupertino(context, data, locale)
        : _material(theme, data, locale);
    final placement = switch (data.labelPlacement ?? MmNrcLabelPlacement.auto) {
      MmNrcLabelPlacement.auto =>
        locale == MmNrcLocale.myanmar
            ? MmNrcLabelPlacement.above
            : MmNrcLabelPlacement.floating,
      final explicit => explicit,
    };
    return style._withPlacement(
      platform == MmNrcPlatform.cupertino
          ? MmNrcLabelPlacement.above
          : placement,
    );
  }

  static MmNrcLocale _localeOf(BuildContext context) =>
      Localizations.maybeLocaleOf(context)?.languageCode == 'my'
      ? MmNrcLocale.myanmar
      : MmNrcLocale.english;

  static TextStyle _merge(TextStyle base, TextStyle? override) =>
      base.merge(override);

  static MmNrcStyle _material(
    ThemeData theme,
    MmNrcThemeData data,
    MmNrcLocale locale,
  ) {
    final scheme = theme.colorScheme;
    final input = theme.inputDecorationTheme;
    final text = theme.textTheme;
    final body = text.bodyLarge ?? const TextStyle(fontSize: 16);
    final border = input.border;
    final inheritedRadius = border is OutlineInputBorder
        ? border.borderRadius.resolve(TextDirection.ltr).topLeft.x
        : null;
    final error = data.errorColor ?? scheme.error;
    return MmNrcStyle(
      platform: MmNrcPlatform.material,
      locale: locale,
      labelPlacement: MmNrcLabelPlacement.floating,
      brightness: theme.brightness,
      primaryColor: data.primaryColor ?? scheme.primary,
      errorColor: error,
      foregroundColor: scheme.onSurface,
      backgroundColor: scheme.surface,
      fillColor:
          data.fillColor ?? input.fillColor ?? scheme.surfaceContainerHighest,
      borderColor: data.borderColor ?? scheme.outline,
      disabledColor: scheme.onSurface.withValues(alpha: 0.38),
      borderRadius: BorderRadius.circular(
        data.borderRadius ?? inheritedRadius ?? defaultMaterialRadius,
      ),
      spacing: data.spacing ?? defaultSpacing,
      filled: data.filled ?? input.filled,
      density: data.density ?? theme.visualDensity,
      textStyle: _merge(body.copyWith(color: scheme.onSurface), data.textStyle),
      labelStyle: _merge(
        (input.labelStyle ?? body).copyWith(color: scheme.onSurfaceVariant),
        data.labelStyle,
      ),
      hintStyle: _merge(
        (input.hintStyle ?? body).copyWith(color: scheme.onSurfaceVariant),
        data.hintStyle,
      ),
      itemTextStyle: _merge(
        body.copyWith(color: scheme.onSurface),
        data.itemTextStyle,
      ),
      errorStyle: _merge(
        (input.errorStyle ?? text.bodySmall ?? const TextStyle(fontSize: 12))
            .copyWith(color: error),
        data.errorStyle,
      ),
    );
  }

  static MmNrcStyle _cupertino(
    BuildContext context,
    MmNrcThemeData data,
    MmNrcLocale locale,
  ) {
    final theme = CupertinoTheme.of(context);
    Color resolve(Color color) => CupertinoDynamicColor.resolve(color, context);
    final base = theme.textTheme.textStyle;
    final error = data.errorColor ?? resolve(CupertinoColors.systemRed);
    final label = resolve(CupertinoColors.label);
    return MmNrcStyle(
      platform: MmNrcPlatform.cupertino,
      locale: locale,
      labelPlacement: MmNrcLabelPlacement.floating,
      brightness: CupertinoTheme.brightnessOf(context),
      primaryColor: data.primaryColor ?? resolve(theme.primaryColor),
      errorColor: error,
      foregroundColor: label,
      backgroundColor: resolve(theme.scaffoldBackgroundColor),
      fillColor: data.fillColor ?? resolve(CupertinoColors.tertiarySystemFill),
      borderColor: data.borderColor ?? resolve(CupertinoColors.separator),
      disabledColor: resolve(CupertinoColors.quaternaryLabel),
      borderRadius: BorderRadius.circular(
        data.borderRadius ?? defaultCupertinoRadius,
      ),
      spacing: data.spacing ?? defaultSpacing,
      filled: data.filled ?? false,
      density: data.density ?? VisualDensity.standard,
      textStyle: _merge(base.copyWith(color: label), data.textStyle),
      labelStyle: _merge(
        base.copyWith(color: resolve(CupertinoColors.secondaryLabel)),
        data.labelStyle,
      ),
      hintStyle: _merge(
        base.copyWith(color: resolve(CupertinoColors.placeholderText)),
        data.hintStyle,
      ),
      itemTextStyle: _merge(base.copyWith(color: label), data.itemTextStyle),
      errorStyle: _merge(
        base.copyWith(color: error, fontSize: 13),
        data.errorStyle,
      ),
    );
  }

  /// The resolved design language: never [MmNrcPlatform.auto].
  final MmNrcPlatform platform;

  /// Language for labels, messages and names.
  final MmNrcLocale locale;

  /// Where fields show labels: [MmNrcLabelPlacement.floating] or
  /// [MmNrcLabelPlacement.above], never `auto`. Always `above` for
  /// Cupertino.
  final MmNrcLabelPlacement labelPlacement;

  /// Whether labels go above fields rather than inside them.
  bool get labelsAbove => labelPlacement == MmNrcLabelPlacement.above;

  MmNrcStyle _withPlacement(MmNrcLabelPlacement placement) => MmNrcStyle(
    platform: platform,
    locale: locale,
    labelPlacement: placement,
    brightness: brightness,
    primaryColor: primaryColor,
    errorColor: errorColor,
    foregroundColor: foregroundColor,
    backgroundColor: backgroundColor,
    fillColor: fillColor,
    borderColor: borderColor,
    disabledColor: disabledColor,
    borderRadius: borderRadius,
    spacing: spacing,
    filled: filled,
    density: density,
    textStyle: textStyle,
    labelStyle: labelStyle,
    hintStyle: hintStyle,
    itemTextStyle: itemTextStyle,
    errorStyle: errorStyle,
  );

  /// Light or dark, from the app theme.
  final Brightness brightness;

  /// Accent for focus, selection and active states.
  final Color primaryColor;

  /// Color for error borders and messages.
  final Color errorColor;

  /// Default color for text and icons.
  final Color foregroundColor;

  /// Background of surfaces such as menus, sheets and dialogs.
  final Color backgroundColor;

  /// Background of filled fields.
  final Color fillColor;

  /// Border color of unfocused fields.
  final Color borderColor;

  /// Color for disabled text and borders.
  final Color disabledColor;

  /// Corner radius of fields, menus and dialogs.
  final BorderRadius borderRadius;

  /// Gap between parts of composite widgets.
  final double spacing;

  /// Whether fields draw a filled background.
  final bool filled;

  /// Compactness of fields and list items.
  final VisualDensity density;

  /// Style for entered text and selected values.
  final TextStyle textStyle;

  /// Style for field labels.
  final TextStyle labelStyle;

  /// Style for hints and placeholders.
  final TextStyle hintStyle;

  /// Style for items in menus and pickers.
  final TextStyle itemTextStyle;

  /// Style for validation messages.
  final TextStyle errorStyle;

  /// Whether to render Cupertino widgets.
  bool get isCupertino => platform == MmNrcPlatform.cupertino;
}
