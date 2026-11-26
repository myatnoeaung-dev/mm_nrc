import 'package:flutter/widgets.dart';

/// Per-widget decoration for NRC fields, applied on both Material and
/// Cupertino.
///
/// Fields left `null` fall back to the widget's built-in label and the
/// resolved `MmNrcStyle`.
///
/// ```dart
/// const MmNrcDecoration(
///   labelText: 'NRC Number',
///   hintText: 'Enter NRC number',
///   borderRadius: 12,
///   filled: true,
/// )
/// ```
@immutable
class MmNrcDecoration {
  /// Creates a decoration. All fields are optional.
  const MmNrcDecoration({
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.filled,
    this.fillColor,
    this.borderRadius,
    this.contentPadding,
  });

  /// Label shown above or inside the field. Pass an empty string to hide
  /// the built-in label.
  final String? labelText;

  /// Hint or placeholder shown when the field is empty.
  final String? hintText;

  /// Help text shown below the field.
  final String? helperText;

  /// Error shown below the field, overriding validation errors.
  final String? errorText;

  /// Widget before the input.
  final Widget? prefixIcon;

  /// Widget after the input, before any built-in clear button.
  final Widget? suffixIcon;

  /// Whether to fill the background. Overrides `MmNrcStyle.filled`.
  final bool? filled;

  /// Background color when filled. Overrides `MmNrcStyle.fillColor`.
  final Color? fillColor;

  /// Corner radius. Overrides `MmNrcStyle.borderRadius`.
  final double? borderRadius;

  /// Padding around the input content.
  final EdgeInsetsGeometry? contentPadding;

  /// Returns a copy with the given fields replaced.
  MmNrcDecoration copyWith({
    String? labelText,
    String? hintText,
    String? helperText,
    String? errorText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    bool? filled,
    Color? fillColor,
    double? borderRadius,
    EdgeInsetsGeometry? contentPadding,
  }) {
    return MmNrcDecoration(
      labelText: labelText ?? this.labelText,
      hintText: hintText ?? this.hintText,
      helperText: helperText ?? this.helperText,
      errorText: errorText ?? this.errorText,
      prefixIcon: prefixIcon ?? this.prefixIcon,
      suffixIcon: suffixIcon ?? this.suffixIcon,
      filled: filled ?? this.filled,
      fillColor: fillColor ?? this.fillColor,
      borderRadius: borderRadius ?? this.borderRadius,
      contentPadding: contentPadding ?? this.contentPadding,
    );
  }
}
