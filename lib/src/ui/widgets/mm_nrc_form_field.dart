import 'package:flutter/material.dart';

import '../../core/data/mm_nrc_data.dart';
import '../../core/mm_nrc_locale.dart';
import '../../core/mm_nrc_normalizer.dart';
import '../../core/mm_nrc_value.dart';
import '../../model/state.dart';
import '../../model/township.dart';
import '../../model/type.dart';
import '../localization/mm_nrc_localizations.dart';
import '../theme/mm_nrc_style.dart';
import '../theme/mm_nrc_theme_data.dart';
import 'mm_nrc_controller.dart';
import 'mm_nrc_decoration.dart';
import 'mm_nrc_dropdown.dart';
import 'mm_nrc_input.dart';

/// A complete NRC entry field: state/region, township, NRC type and
/// registration number, adapted to Material or Cupertino.
///
/// ```dart
/// MmNrcFormField(
///   onChanged: (value) {},
///   validator: (value) => value == null ? 'Please enter NRC' : null,
/// )
/// ```
///
/// Works inside a [Form]: `validate`, `save` and `reset` include it. The
/// layout is one row on wide screens and two rows on narrow ones.
///
/// [onChanged], [onSaved] and [validator] receive the complete
/// [MmNrcValue], or `null` while any part is missing. Use [controller] or
/// [onSelectionChanged] to observe partial input.
class MmNrcFormField extends StatefulWidget {
  /// Creates an NRC entry field.
  const MmNrcFormField({
    super.key,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.onSelectionChanged,
    this.onSaved,
    this.validator,
    this.isRequired = true,
    this.autovalidateMode,
    this.enabled = true,
    this.readOnly = false,
    this.showSearch = true,
    this.locale,
    this.localizations,
    this.theme,
    this.decoration = const MmNrcDecoration(),
    this.stateDecoration,
    this.townshipDecoration,
    this.typeDecoration,
    this.numberDecoration,
    this.stateItemBuilder,
    this.townshipItemBuilder,
    this.typeItemBuilder,
    this.wideLayoutMinWidth = 560,
  }) : assert(
         controller == null || initialValue == null,
         'Provide either controller or initialValue, not both.',
       );

  /// Reads and sets the field. If null, the widget manages its own.
  final MmNrcController? controller;

  /// Initial NRC when no [controller] is given.
  final MmNrcValue? initialValue;

  /// Called when the complete NRC changes; `null` while incomplete.
  final ValueChanged<MmNrcValue?>? onChanged;

  /// Called on every edit with the partial input.
  final ValueChanged<MmNrcSelection>? onSelectionChanged;

  /// Called by `FormState.save` with the complete NRC or `null`.
  final FormFieldSetter<MmNrcValue>? onSaved;

  /// Custom validation, replacing the built-in rules. Receives the complete
  /// NRC or `null` while incomplete.
  ///
  /// When null, the built-in rules apply: a missing part gives a localized
  /// message such as "Select a township"; an empty field is an error only
  /// when [isRequired] is true.
  final FormFieldValidator<MmNrcValue>? validator;

  /// Whether the built-in rules reject an empty field.
  final bool isRequired;

  /// When to validate automatically.
  final AutovalidateMode? autovalidateMode;

  /// Whether the field accepts interaction and takes part in validation.
  final bool enabled;

  /// Shows the value without allowing changes.
  final bool readOnly;

  /// Whether state and township lists can be searched.
  final bool showSearch;

  /// Language for labels, names and digits. Defaults to the inherited
  /// locale.
  final MmNrcLocale? locale;

  /// Custom labels and messages. Defaults to `MmNrcLocalizations.of`.
  final MmNrcLocalizations? localizations;

  /// Style overrides for this widget only.
  final MmNrcThemeData? theme;

  /// Group label, helper and error text, plus the fill and shape for every
  /// part. Its `hintText` goes to the number input.
  final MmNrcDecoration decoration;

  /// Decoration for the state selector, merged over [decoration].
  final MmNrcDecoration? stateDecoration;

  /// Decoration for the township selector, merged over [decoration].
  final MmNrcDecoration? townshipDecoration;

  /// Decoration for the type selector, merged over [decoration].
  final MmNrcDecoration? typeDecoration;

  /// Decoration for the number input, merged over [decoration].
  final MmNrcDecoration? numberDecoration;

  /// Custom rows in the state list.
  final MmNrcItemBuilder<StateDivision>? stateItemBuilder;

  /// Custom rows in the township list.
  final MmNrcItemBuilder<Township>? townshipItemBuilder;

  /// Custom rows in the type list.
  final MmNrcItemBuilder<Types>? typeItemBuilder;

  /// Minimum width for the single-row layout.
  final double wideLayoutMinWidth;

  @override
  State<MmNrcFormField> createState() => _MmNrcFormFieldState();
}

class _MmNrcFormFieldState extends State<MmNrcFormField> {
  MmNrcController? _ownController;
  final _numberController = TextEditingController();
  final _fieldKey = GlobalKey<FormFieldState<MmNrcSelection>>();
  late MmNrcSelection _initialSelection;
  MmNrcValue? _lastValue;

  MmNrcController get _controller =>
      widget.controller ?? (_ownController ??= MmNrcController());

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _ownController = MmNrcController(widget.initialValue);
    }
    _initialSelection = _controller.value;
    _lastValue = _controller.nrc;
    _controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(MmNrcFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(
        _onControllerChanged,
      );
      if (widget.controller != null) {
        _ownController?.dispose();
        _ownController = null;
      } else {
        _ownController = MmNrcController(oldWidget.controller?.nrc);
      }
      _controller.addListener(_onControllerChanged);
      // Notifying the Form is not allowed during build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onControllerChanged();
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _ownController?.dispose();
    _numberController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final selection = _controller.value;
    _syncNumberText();
    _fieldKey.currentState?.didChange(selection);
    widget.onSelectionChanged?.call(selection);
    final value = selection.value;
    if (value != _lastValue) {
      _lastValue = value;
      widget.onChanged?.call(value);
    }
    if (mounted) setState(() {});
  }

  void _update(MmNrcSelection selection) => _controller.value = selection;

  /// Digit converter of the localizations used in the last build.
  String Function(String)? _digits;

  /// Shows the controller's number in the number input, in the display
  /// script. Never called during build: changing the text notifies the
  /// input's FormField, which notifies the enclosing Form.
  void _syncNumberText() {
    final digits = _digits;
    if (digits == null) return;
    final number = _controller.value.number;
    final shown = MmNrcNormalizer.toEnglishDigits(_numberController.text);
    final desired = digits(number);
    if (shown != number || _numberController.text != desired) {
      _numberController.text = desired;
    }
  }

  void _updateDigits(MmNrcLocalizations l10n) {
    final first = _digits == null;
    final changed = first || l10n.digits('0') != _digits!('0');
    _digits = l10n.digits;
    if (!changed) return;
    if (first) {
      // The number input does not exist yet, so nothing listens.
      _syncNumberText();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncNumberText();
      });
    }
  }

  String? _validate(MmNrcSelection? selection, MmNrcLocalizations l10n) {
    // FormState.validate also calls validators of disabled fields.
    if (!widget.enabled) return null;
    final current = selection ?? MmNrcSelection.empty;
    if (widget.validator != null) return widget.validator!(current.value);
    if (current.isEmpty && !widget.isRequired) return null;
    final error = current.error;
    return error == null ? null : l10n.validationMessage(error);
  }

  MmNrcDecoration _part(MmNrcDecoration? specific, String label) {
    final group = widget.decoration;
    return MmNrcDecoration(
      labelText: specific?.labelText ?? label,
      hintText: specific?.hintText,
      helperText: specific?.helperText,
      prefixIcon: specific?.prefixIcon,
      suffixIcon: specific?.suffixIcon,
      filled: specific?.filled ?? group.filled,
      fillColor: specific?.fillColor ?? group.fillColor,
      borderRadius: specific?.borderRadius ?? group.borderRadius,
      contentPadding: specific?.contentPadding ?? group.contentPadding,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.locale == null
        ? widget.theme
        : (widget.theme ?? const MmNrcThemeData()).copyWith(
            locale: widget.locale,
          );
    final style = MmNrcStyle.of(context, theme);
    final l10n =
        widget.localizations ?? MmNrcLocalizations.of(context, widget.locale);
    _updateDigits(l10n);
    return _ResettableFormField(
      key: _fieldKey,
      initialValue: _controller.value,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      validator: (selection) => _validate(selection, l10n),
      onSaved: (selection) => widget.onSaved?.call(selection?.value),
      whenReset: () => _update(_initialSelection),
      builder: (field) => _layout(style, theme, l10n, field.errorText),
    );
  }

  Widget _layout(
    MmNrcStyle style,
    MmNrcThemeData? theme,
    MmNrcLocalizations l10n,
    String? errorText,
  ) {
    final selection = _controller.value;
    final interactive = widget.enabled && !widget.readOnly;
    final townships = selection.state == null
        ? const <Township>[]
        : MmNrcData.townshipsOf(selection.state!);

    final state = MmNrcDropdown<StateDivision>(
      items: MmNrcData.states,
      value: selection.state,
      itemLabel: l10n.stateNumber,
      itemSearchText: (s) =>
          '${s.number.en} ${s.number.mm} ${s.name.en} ${s.name.mm}',
      itemBuilder:
          widget.stateItemBuilder ??
          (context, s, _) => Text(
            '${l10n.stateNumber(s)}  ${l10n.stateName(s)}',
            style: style.itemTextStyle,
          ),
      onChanged: interactive ? (s) => _update(selection.withState(s)) : null,
      showSearch: widget.showSearch,
      decoration: _part(widget.stateDecoration, l10n.stateLabel),
      theme: theme,
      locale: l10n.locale,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
    );
    final township = MmNrcDropdown<Township>(
      items: townships,
      value: selection.township,
      itemLabel: l10n.townshipShort,
      itemSearchText: (t) =>
          '${t.short.en} ${t.short.mm} ${t.name.en} ${t.name.mm}',
      itemBuilder:
          widget.townshipItemBuilder ??
          (context, t, _) => Text(
            '${l10n.townshipShort(t)}  ${l10n.townshipName(t)}',
            style: style.itemTextStyle,
          ),
      onChanged: interactive ? (t) => _update(selection.withTownship(t)) : null,
      showSearch: widget.showSearch,
      emptyText: selection.state == null ? l10n.selectStateFirst : null,
      decoration: _part(widget.townshipDecoration, l10n.townshipLabel),
      theme: theme,
      locale: l10n.locale,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
    );
    final type = MmNrcDropdown<Types>(
      items: MmNrcData.types,
      value: selection.type,
      itemLabel: l10n.typeName,
      itemBuilder:
          widget.typeItemBuilder ??
          (context, t, _) =>
              Text('${t.name.en}  ${t.name.mm}', style: style.itemTextStyle),
      onChanged: interactive ? (t) => _update(selection.withType(t)) : null,
      showSearch: false,
      decoration: _part(widget.typeDecoration, l10n.typeLabel),
      theme: theme,
      locale: l10n.locale,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
    );
    final number = MmNrcInput(
      controller: _numberController,
      onChanged: (digits) => _update(selection.withNumber(digits)),
      decoration: _part(widget.numberDecoration, l10n.numberLabel).copyWith(
        hintText:
            widget.numberDecoration?.hintText ?? widget.decoration.hintText,
      ),
      theme: theme,
      locale: l10n.locale,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      textInputAction: TextInputAction.done,
    );

    final gap = SizedBox(width: style.spacing, height: style.spacing);
    final label = widget.decoration.labelText;
    final message = widget.decoration.errorText ?? errorText;
    final helper = widget.decoration.helperText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null && label.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: style.spacing / 2),
            child: Text(
              label,
              style: style.labelStyle.copyWith(
                color: message != null ? style.errorColor : null,
              ),
            ),
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= widget.wideLayoutMinWidth) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: state),
                  gap,
                  Expanded(flex: 3, child: township),
                  gap,
                  Expanded(flex: 2, child: type),
                  gap,
                  Expanded(flex: 3, child: number),
                ],
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: state),
                    gap,
                    Expanded(flex: 3, child: township),
                  ],
                ),
                gap,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: type),
                    gap,
                    Expanded(flex: 3, child: number),
                  ],
                ),
              ],
            );
          },
        ),
        if (message != null || helper != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              message ?? helper!,
              style: message != null
                  ? style.errorStyle
                  : style.hintStyle.copyWith(
                      fontSize: style.errorStyle.fontSize,
                    ),
            ),
          ),
      ],
    );
  }
}

/// A [FormField] that reports `FormState.reset`, so the controller can be
/// reset too.
///
/// `FormField.onReset` does the same but needs a newer Flutter than the
/// package's minimum (3.32).
class _ResettableFormField extends FormField<MmNrcSelection> {
  const _ResettableFormField({
    super.key,
    required super.builder,
    required this.whenReset,
    super.initialValue,
    super.validator,
    super.onSaved,
    super.enabled,
    super.autovalidateMode,
  });

  final VoidCallback whenReset;

  @override
  FormFieldState<MmNrcSelection> createState() => _ResettableFormFieldState();
}

class _ResettableFormFieldState extends FormFieldState<MmNrcSelection> {
  @override
  void reset() {
    super.reset();
    (widget as _ResettableFormField).whenReset();
  }
}
