// Internal building blocks shared by the NRC widgets. Not exported.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/mm_nrc_style.dart';
import '../widgets/mm_nrc_decoration.dart';

/// Screen width below which modals are shown as bottom sheets instead of
/// centered dialogs.
const double kMmNrcCompactWidth = 600;

/// Whether [context] has a compact (phone-sized) width.
bool isCompactWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width < kMmNrcCompactWidth;

/// Content padding adjusted for [density].
EdgeInsetsGeometry densePadding(VisualDensity density, {double base = 16}) {
  final vertical = (base + density.vertical * 2).clamp(4.0, 32.0);
  final horizontal = (12 + density.horizontal * 2).clamp(4.0, 24.0);
  return EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical);
}

/// Builds a Material [InputDecoration] from [style] and [decoration].
InputDecoration materialDecoration({
  required MmNrcStyle style,
  required MmNrcDecoration decoration,
  required String? label,
  String? hint,
  String? errorText,
  Widget? suffix,
}) {
  final radius = decoration.borderRadius == null
      ? style.borderRadius
      : BorderRadius.circular(decoration.borderRadius!);
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
  final filled = decoration.filled ?? style.filled;
  return InputDecoration(
    labelText: (label?.isEmpty ?? true) ? null : label,
    labelStyle: style.labelStyle,
    floatingLabelStyle: style.labelStyle.copyWith(color: style.primaryColor),
    hintText: hint,
    hintStyle: style.hintStyle,
    helperText: decoration.helperText,
    errorText: decoration.errorText ?? errorText,
    errorStyle: style.errorStyle,
    errorMaxLines: 2,
    prefixIcon: decoration.prefixIcon,
    suffixIcon: suffix,
    filled: filled,
    fillColor: decoration.fillColor ?? style.fillColor,
    isDense: style.density.vertical < 0,
    contentPadding: decoration.contentPadding ?? densePadding(style.density),
    border: border(style.borderColor),
    enabledBorder: border(style.borderColor),
    focusedBorder: border(style.primaryColor, 2),
    errorBorder: border(style.errorColor),
    focusedErrorBorder: border(style.errorColor, 2),
    disabledBorder: border(style.disabledColor),
  );
}

/// A fixed line height for labels above fields, so fields in the same row
/// line up even when Myanmar labels have different stacked marks.
const _labelStrut = StrutStyle(
  fontSize: 14,
  height: 1.6,
  forceStrutHeight: true,
);

/// Shows [label] above [child]; used by Material fields when
/// `MmNrcStyle.labelsAbove` is true. Returns [child] unchanged when there
/// is no label.
Widget labelAbove({
  required MmNrcStyle style,
  required String? label,
  required Widget child,
  bool hasError = false,
  bool enabled = true,
}) {
  if (label == null || label.isEmpty) return child;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 6, left: 2),
        child: Text(
          label,
          strutStyle: _labelStrut,
          style: style.labelStyle.copyWith(
            fontSize: 14,
            color: hasError
                ? style.errorColor
                : enabled
                ? null
                : style.disabledColor,
          ),
        ),
      ),
      child,
    ],
  );
}

/// A Cupertino field frame: optional label above, a bordered or filled
/// box around [child], and helper or error text below.
class CupertinoFieldShell extends StatelessWidget {
  /// Creates a field frame.
  const CupertinoFieldShell({
    super.key,
    required this.style,
    required this.decoration,
    required this.child,
    this.label,
    this.errorText,
    this.focused = false,
    this.enabled = true,
  });

  /// Resolved style.
  final MmNrcStyle style;

  /// Widget-level decoration.
  final MmNrcDecoration decoration;

  /// The input or value inside the frame.
  final Widget child;

  /// Label above the frame; hidden when null or empty.
  final String? label;

  /// Error shown below the frame.
  final String? errorText;

  /// Whether to draw the focus color.
  final bool focused;

  /// Whether the field is enabled.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final error = decoration.errorText ?? errorText;
    final filled = decoration.filled ?? style.filled;
    final radius = decoration.borderRadius == null
        ? style.borderRadius
        : BorderRadius.circular(decoration.borderRadius!);
    final borderColor = error != null
        ? style.errorColor
        : focused
        ? style.primaryColor
        : style.borderColor;
    final effectiveLabel = decoration.labelText ?? label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (effectiveLabel != null && effectiveLabel.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 2),
            child: Text(
              effectiveLabel,
              strutStyle: _labelStrut,
              style: style.labelStyle.copyWith(
                fontSize: 13,
                color: error != null ? style.errorColor : null,
              ),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: filled ? (decoration.fillColor ?? style.fillColor) : null,
            borderRadius: radius,
            border: Border.all(
              color: enabled ? borderColor : style.disabledColor,
              width: focused || error != null ? 1.5 : 1,
            ),
          ),
          child: child,
        ),
        if (error != null || decoration.helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 2),
            child: Text(
              error ?? decoration.helperText!,
              style: error != null
                  ? style.errorStyle
                  : style.hintStyle.copyWith(fontSize: 13),
            ),
          ),
      ],
    );
  }
}

/// A list row that works with touch, mouse and keyboard (focusable,
/// activated with Enter or Space) on both design languages.
class SelectableTile extends StatefulWidget {
  /// Creates a selectable row.
  const SelectableTile({
    super.key,
    required this.style,
    required this.selected,
    required this.onTap,
    required this.child,
    this.autofocus = false,
  });

  /// Resolved style.
  final MmNrcStyle style;

  /// Whether this row is the current value.
  final bool selected;

  /// Called on tap or keyboard activation.
  final VoidCallback onTap;

  /// Row content.
  final Widget child;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<SelectableTile> createState() => _SelectableTileState();
}

class _SelectableTileState extends State<SelectableTile> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final highlight = _focused || _hovered;
    return Semantics(
      button: true,
      selected: widget.selected,
      child: FocusableActionDetector(
        autofocus: widget.autofocus,
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Container(
            constraints: BoxConstraints(
              minHeight: 44 + style.density.vertical * 4,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: highlight
                  ? style.primaryColor.withValues(alpha: 0.10)
                  : null,
              border: _focused
                  ? Border.all(color: style.primaryColor, width: 2)
                  : null,
            ),
            child: Row(
              children: [
                Expanded(child: widget.child),
                if (widget.selected)
                  Icon(
                    style.isCupertino ? CupertinoIcons.check_mark : Icons.check,
                    size: 20,
                    color: style.primaryColor,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows [builder] as a bottom sheet on compact widths and as a centered
/// dialog on wider screens, in the design language of [style].
///
/// On compact widths the sheet takes 75% of the screen height when
/// [fitContent] is false (for scrolling lists), or sizes to its content up
/// to 90% when true.
Future<T?> showMmNrcModal<T>({
  required BuildContext context,
  required MmNrcStyle style,
  required WidgetBuilder builder,
  double maxWidth = 480,
  double maxHeight = 640,
  bool fitContent = false,
}) {
  final compact = isCompactWidth(context);
  Widget sheetBody(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return fitContent
        ? ConstrainedBox(
            constraints: BoxConstraints(maxHeight: height * 0.9),
            child: builder(context),
          )
        : SizedBox(height: height * 0.75, child: builder(context));
  }

  Widget surface(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
    child: builder(context),
  );
  if (style.isCupertino) {
    if (compact) {
      return showCupertinoModalPopup<T>(
        context: context,
        builder: (context) => SafeArea(
          top: false,
          child: CupertinoPopupSurface(child: sheetBody(context)),
        ),
      );
    }
    return showCupertinoDialog<T>(
      context: context,
      barrierDismissible: true,
      builder: (context) =>
          Center(child: CupertinoPopupSurface(child: surface(context))),
    );
  }
  if (compact) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: style.borderRadius.topLeft + const Radius.circular(12),
        ),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: sheetBody(context),
      ),
    );
  }
  return showDialog<T>(
    context: context,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: style.borderRadius + BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: surface(context),
    ),
  );
}
