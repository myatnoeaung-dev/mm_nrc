import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/mm_nrc_locale.dart';
import '../../core/mm_nrc_value.dart';
import '../adaptive/mm_nrc_adaptive.dart';
import '../localization/mm_nrc_localizations.dart';
import '../theme/mm_nrc_style.dart';
import '../theme/mm_nrc_theme_data.dart';
import 'mm_nrc_controller.dart';
import 'mm_nrc_form_field.dart';

/// A complete NRC selection panel with title, cancel and done actions.
///
/// Usually opened with [MmNrcPicker.show], which presents it as:
///
/// * a Material bottom sheet (Android, narrow web) or a Cupertino modal
///   popup (iOS) on compact widths;
/// * a centered dialog on wider screens (desktop, tablets, wide web).
///
/// It can also be embedded directly; [onDone] and [onCancel] then replace
/// popping the route.
class MmNrcPicker extends StatefulWidget {
  /// Creates a picker panel.
  const MmNrcPicker({
    super.key,
    this.initialValue,
    this.onDone,
    this.onCancel,
    this.title,
    this.locale,
    this.localizations,
    this.theme,
    this.showSearch = true,
  });

  /// NRC shown when the picker opens.
  final MmNrcValue? initialValue;

  /// Called with the valid NRC when the user confirms. Defaults to popping
  /// the route with the value.
  final ValueChanged<MmNrcValue>? onDone;

  /// Called when the user cancels. Defaults to popping the route with null.
  final VoidCallback? onCancel;

  /// Title. Defaults to the localized "Select NRC".
  final String? title;

  /// Language for labels, names and digits.
  final MmNrcLocale? locale;

  /// Custom labels and messages.
  final MmNrcLocalizations? localizations;

  /// Style overrides.
  final MmNrcThemeData? theme;

  /// Whether state and township lists can be searched.
  final bool showSearch;

  /// Opens the picker and returns the chosen NRC, or `null` if dismissed.
  ///
  /// ```dart
  /// final result = await MmNrcPicker.show(context: context);
  /// ```
  static Future<MmNrcValue?> show({
    required BuildContext context,
    MmNrcValue? initialValue,
    String? title,
    MmNrcLocale? locale,
    MmNrcLocalizations? localizations,
    MmNrcThemeData? theme,
    bool showSearch = true,
  }) {
    final style = MmNrcStyle.of(context, theme);
    return showMmNrcModal<MmNrcValue>(
      context: context,
      style: style,
      maxWidth: 520,
      maxHeight: 520,
      fitContent: true,
      builder: (context) => MmNrcPicker(
        initialValue: initialValue,
        title: title,
        locale: locale,
        localizations: localizations,
        theme: theme,
        showSearch: showSearch,
      ),
    );
  }

  @override
  State<MmNrcPicker> createState() => _MmNrcPickerState();
}

class _MmNrcPickerState extends State<MmNrcPicker> {
  late final MmNrcController _controller = MmNrcController(widget.initialValue);
  final _formKey = GlobalKey<FormState>();
  bool _submitted = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _cancel() {
    if (widget.onCancel != null) {
      widget.onCancel!();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _done() {
    setState(() => _submitted = true);
    final nrc = _controller.nrc;
    if (!_formKey.currentState!.validate() || nrc == null) return;
    if (widget.onDone != null) {
      widget.onDone!(nrc);
    } else {
      Navigator.of(context).pop(nrc);
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = MmNrcStyle.of(context, widget.theme);
    final l10n =
        widget.localizations ?? MmNrcLocalizations.of(context, widget.locale);
    final title = Text(
      widget.title ?? l10n.pickerTitle,
      style: style.textStyle.copyWith(
        fontSize: (style.textStyle.fontSize ?? 16) + 2,
        fontWeight: FontWeight.w600,
      ),
    );
    final form = Form(
      key: _formKey,
      autovalidateMode: _submitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: MmNrcFormField(
        controller: _controller,
        locale: widget.locale ?? l10n.locale,
        localizations: widget.localizations,
        theme: widget.theme,
        showSearch: widget.showSearch,
      ),
    );
    final body = SingleChildScrollView(
      padding: EdgeInsets.all(style.spacing + 8),
      child: form,
    );

    if (style.isCupertino) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                CupertinoButton(
                  onPressed: _cancel,
                  child: Text(
                    l10n.cancelLabel,
                    style: TextStyle(color: style.primaryColor),
                  ),
                ),
                Expanded(child: Center(child: title)),
                CupertinoButton(
                  onPressed: _done,
                  child: Text(
                    l10n.doneLabel,
                    style: TextStyle(
                      color: style.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(child: body),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            style.spacing + 12,
            style.spacing + 8,
            style.spacing + 12,
            0,
          ),
          child: title,
        ),
        Flexible(child: body),
        Padding(
          padding: EdgeInsets.fromLTRB(
            style.spacing,
            0,
            style.spacing + 8,
            style.spacing + 4,
          ),
          child: OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 8,
            children: [
              TextButton(onPressed: _cancel, child: Text(l10n.cancelLabel)),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: style.primaryColor,
                ),
                onPressed: _done,
                child: Text(l10n.doneLabel),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
