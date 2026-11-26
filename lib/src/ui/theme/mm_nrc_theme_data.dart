import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/mm_nrc_locale.dart';
import 'mm_nrc_label_placement.dart';
import 'mm_nrc_platform.dart';

/// Customization for NRC widgets.
///
/// Every field is optional. A `null` field means "inherit": the value comes
/// from an outer configuration or, finally, from the app's `ThemeData` or
/// `CupertinoThemeData`. See `MmNrcStyle.of` for the full resolution order.
///
/// Provide it in one of three ways, from widest to narrowest:
///
/// * As a theme extension, so it animates with theme changes:
///   `ThemeData(extensions: [MmNrcThemeData(borderRadius: 12)])`.
/// * With an [MmNrcTheme] widget around part of the tree.
/// * As a widget's own `theme` parameter.
@immutable
class MmNrcThemeData extends ThemeExtension<MmNrcThemeData>
    with Diagnosticable {
  /// Creates NRC widget customization. All fields default to inherit.
  const MmNrcThemeData({
    this.platform,
    this.locale,
    this.labelPlacement,
    this.primaryColor,
    this.errorColor,
    this.fillColor,
    this.borderColor,
    this.borderRadius,
    this.spacing,
    this.filled,
    this.density,
    this.textStyle,
    this.labelStyle,
    this.hintStyle,
    this.itemTextStyle,
    this.errorStyle,
  });

  /// Design language. Defaults to [MmNrcPlatform.auto].
  final MmNrcPlatform? platform;

  /// Language for labels, messages and names. Defaults to Myanmar when the
  /// app locale's language is `my`, otherwise English.
  final MmNrcLocale? locale;

  /// Where Material fields show labels. Defaults to
  /// [MmNrcLabelPlacement.auto]: above for Myanmar, floating otherwise.
  final MmNrcLabelPlacement? labelPlacement;

  /// Accent for focus, selection and active states.
  final Color? primaryColor;

  /// Color for error borders and messages.
  final Color? errorColor;

  /// Background of filled fields.
  final Color? fillColor;

  /// Border color of unfocused fields.
  final Color? borderColor;

  /// Corner radius of fields, menus and dialogs.
  final double? borderRadius;

  /// Gap between the parts of composite widgets.
  final double? spacing;

  /// Whether fields draw a filled background.
  final bool? filled;

  /// Compactness of fields and list items.
  final VisualDensity? density;

  /// Style for entered text and selected values. Merged onto the inherited
  /// style, so a partial style (for example only `fontSize`) works.
  final TextStyle? textStyle;

  /// Style for field labels. Merged onto the inherited style.
  final TextStyle? labelStyle;

  /// Style for hints and placeholders. Merged onto the inherited style.
  final TextStyle? hintStyle;

  /// Style for items in menus and pickers. Merged onto the inherited style.
  final TextStyle? itemTextStyle;

  /// Style for validation messages. Merged onto the inherited style.
  final TextStyle? errorStyle;

  @override
  MmNrcThemeData copyWith({
    MmNrcPlatform? platform,
    MmNrcLocale? locale,
    MmNrcLabelPlacement? labelPlacement,
    Color? primaryColor,
    Color? errorColor,
    Color? fillColor,
    Color? borderColor,
    double? borderRadius,
    double? spacing,
    bool? filled,
    VisualDensity? density,
    TextStyle? textStyle,
    TextStyle? labelStyle,
    TextStyle? hintStyle,
    TextStyle? itemTextStyle,
    TextStyle? errorStyle,
  }) {
    return MmNrcThemeData(
      platform: platform ?? this.platform,
      locale: locale ?? this.locale,
      labelPlacement: labelPlacement ?? this.labelPlacement,
      primaryColor: primaryColor ?? this.primaryColor,
      errorColor: errorColor ?? this.errorColor,
      fillColor: fillColor ?? this.fillColor,
      borderColor: borderColor ?? this.borderColor,
      borderRadius: borderRadius ?? this.borderRadius,
      spacing: spacing ?? this.spacing,
      filled: filled ?? this.filled,
      density: density ?? this.density,
      textStyle: textStyle ?? this.textStyle,
      labelStyle: labelStyle ?? this.labelStyle,
      hintStyle: hintStyle ?? this.hintStyle,
      itemTextStyle: itemTextStyle ?? this.itemTextStyle,
      errorStyle: errorStyle ?? this.errorStyle,
    );
  }

  /// Returns this data with the non-null fields of [other] applied on top.
  ///
  /// Text styles are merged rather than replaced.
  MmNrcThemeData merge(MmNrcThemeData? other) {
    if (other == null) return this;
    TextStyle? mergeStyle(TextStyle? a, TextStyle? b) => a?.merge(b) ?? b;
    return copyWith(
      platform: other.platform,
      locale: other.locale,
      labelPlacement: other.labelPlacement,
      primaryColor: other.primaryColor,
      errorColor: other.errorColor,
      fillColor: other.fillColor,
      borderColor: other.borderColor,
      borderRadius: other.borderRadius,
      spacing: other.spacing,
      filled: other.filled,
      density: other.density,
    ).copyWith(
      textStyle: mergeStyle(textStyle, other.textStyle),
      labelStyle: mergeStyle(labelStyle, other.labelStyle),
      hintStyle: mergeStyle(hintStyle, other.hintStyle),
      itemTextStyle: mergeStyle(itemTextStyle, other.itemTextStyle),
      errorStyle: mergeStyle(errorStyle, other.errorStyle),
    );
  }

  @override
  MmNrcThemeData lerp(covariant MmNrcThemeData? other, double t) {
    if (other == null) return this;
    T? pick<T>(T? a, T? b) => t < 0.5 ? a : b;
    return MmNrcThemeData(
      platform: pick(platform, other.platform),
      locale: pick(locale, other.locale),
      labelPlacement: pick(labelPlacement, other.labelPlacement),
      primaryColor: Color.lerp(primaryColor, other.primaryColor, t),
      errorColor: Color.lerp(errorColor, other.errorColor, t),
      fillColor: Color.lerp(fillColor, other.fillColor, t),
      borderColor: Color.lerp(borderColor, other.borderColor, t),
      borderRadius: lerpDouble(borderRadius, other.borderRadius, t),
      spacing: lerpDouble(spacing, other.spacing, t),
      filled: pick(filled, other.filled),
      density: density == null || other.density == null
          ? pick(density, other.density)
          : VisualDensity.lerp(density!, other.density!, t),
      textStyle: TextStyle.lerp(textStyle, other.textStyle, t),
      labelStyle: TextStyle.lerp(labelStyle, other.labelStyle, t),
      hintStyle: TextStyle.lerp(hintStyle, other.hintStyle, t),
      itemTextStyle: TextStyle.lerp(itemTextStyle, other.itemTextStyle, t),
      errorStyle: TextStyle.lerp(errorStyle, other.errorStyle, t),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MmNrcThemeData &&
        other.platform == platform &&
        other.locale == locale &&
        other.labelPlacement == labelPlacement &&
        other.primaryColor == primaryColor &&
        other.errorColor == errorColor &&
        other.fillColor == fillColor &&
        other.borderColor == borderColor &&
        other.borderRadius == borderRadius &&
        other.spacing == spacing &&
        other.filled == filled &&
        other.density == density &&
        other.textStyle == textStyle &&
        other.labelStyle == labelStyle &&
        other.hintStyle == hintStyle &&
        other.itemTextStyle == itemTextStyle &&
        other.errorStyle == errorStyle;
  }

  @override
  int get hashCode => Object.hash(
    platform,
    locale,
    labelPlacement,
    primaryColor,
    errorColor,
    fillColor,
    borderColor,
    borderRadius,
    spacing,
    filled,
    density,
    textStyle,
    labelStyle,
    hintStyle,
    itemTextStyle,
    errorStyle,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<MmNrcPlatform>('platform', platform, defaultValue: null),
      )
      ..add(EnumProperty<MmNrcLocale>('locale', locale, defaultValue: null))
      ..add(
        EnumProperty<MmNrcLabelPlacement>(
          'labelPlacement',
          labelPlacement,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('primaryColor', primaryColor, defaultValue: null))
      ..add(ColorProperty('errorColor', errorColor, defaultValue: null))
      ..add(ColorProperty('fillColor', fillColor, defaultValue: null))
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(DoubleProperty('borderRadius', borderRadius, defaultValue: null))
      ..add(DoubleProperty('spacing', spacing, defaultValue: null))
      ..add(
        FlagProperty(
          'filled',
          value: filled,
          ifTrue: 'filled',
          ifFalse: 'outlined',
        ),
      )
      ..add(
        DiagnosticsProperty<VisualDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'labelStyle',
          labelStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'hintStyle',
          hintStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'itemTextStyle',
          itemTextStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'errorStyle',
          errorStyle,
          defaultValue: null,
        ),
      );
  }
}
