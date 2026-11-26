import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/mm_nrc_locale.dart';
import '../../core/mm_nrc_normalizer.dart';
import '../../core/mm_nrc_parser.dart';
import '../../core/mm_nrc_validator.dart';
import '../adaptive/mm_nrc_adaptive.dart';
import '../localization/mm_nrc_localizations.dart';
import '../theme/mm_nrc_style.dart';
import '../theme/mm_nrc_theme_data.dart';
import 'mm_nrc_decoration.dart';

/// Input for the NRC registration number (the `123456` part).
///
/// Accepts ASCII and Myanmar digits, limits input to
/// [MmNrcParser.numberLength] digits, and shows digits in the script of the
/// active [MmNrcLocale]. [onChanged] always receives ASCII digits.
///
/// Inside a [Form], [validator] takes part in `FormState.validate`. Set
/// [validateNumber] to check the digit count with a localized message.
class MmNrcInput extends StatefulWidget {
  /// Creates a registration number input.
  const MmNrcInput({
    super.key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.validateNumber = false,
    this.autovalidateMode,
    this.decoration = const MmNrcDecoration(),
    this.theme,
    this.locale,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.showClearButton = true,
    this.textInputAction,
  }) : assert(
         controller == null || initialValue == null,
         'Provide either controller or initialValue, not both.',
       );

  /// Holds the displayed text. If null, the widget creates and disposes its
  /// own. The text uses the display script; read ASCII digits with
  /// `MmNrcNormalizer.toEnglishDigits(controller.text)`.
  final TextEditingController? controller;

  /// Initial number when no [controller] is given, in either script.
  final String? initialValue;

  /// Focus node for the text field.
  final FocusNode? focusNode;

  /// Called with the number as ASCII digits whenever it changes.
  final ValueChanged<String>? onChanged;

  /// Called with ASCII digits when the user submits.
  final ValueChanged<String>? onSubmitted;

  /// Validator receiving ASCII digits. Runs after [validateNumber].
  final FormFieldValidator<String>? validator;

  /// Whether to require exactly [MmNrcParser.numberLength] digits, with a
  /// localized message.
  final bool validateNumber;

  /// When to validate automatically.
  final AutovalidateMode? autovalidateMode;

  /// Label, hint, icons and shape overrides.
  final MmNrcDecoration decoration;

  /// Style overrides for this widget only.
  final MmNrcThemeData? theme;

  /// Language for labels and digits. Defaults to the inherited locale.
  final MmNrcLocale? locale;

  /// Whether the input accepts interaction.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether to focus on first build.
  final bool autofocus;

  /// Whether to show a clear button while there is text.
  final bool showClearButton;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  @override
  State<MmNrcInput> createState() => _MmNrcInputState();
}

class _MmNrcInputState extends State<MmNrcInput> {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  final _fieldKey = GlobalKey<FormFieldState<String>>();

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  String get _digits => MmNrcNormalizer.toEnglishDigits(_controller.text);

  @override
  void initState() {
    super.initState();
    if (widget.controller == null && widget.initialValue != null) {
      _ownController = TextEditingController(text: widget.initialValue);
    }
    _controller.addListener(_onControllerChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(MmNrcInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(
        _onControllerChanged,
      );
      if (widget.controller != null) {
        _ownController?.dispose();
        _ownController = null;
      }
      _controller.addListener(_onControllerChanged);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onFocusChanged);
      if (widget.focusNode != null) {
        _ownFocusNode?.dispose();
        _ownFocusNode = null;
      }
      _focusNode.addListener(_onFocusChanged);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _focusNode.removeListener(_onFocusChanged);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final field = _fieldKey.currentState;
    if (field != null && field.value != _digits) field.didChange(_digits);
    setState(() {}); // Clear button visibility.
  }

  void _onFocusChanged() => setState(() {});

  void _onTextChanged(String _) => widget.onChanged?.call(_digits);

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  String? _validate(String? value, MmNrcLocalizations l10n) {
    if (widget.validateNumber) {
      final error = MmNrcValidator.validateNumber(value);
      if (error != null) return l10n.validationMessage(error);
    }
    return widget.validator?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final style = MmNrcStyle.of(
      context,
      widget.locale == null
          ? widget.theme
          : (widget.theme ?? const MmNrcThemeData()).copyWith(
              locale: widget.locale,
            ),
    );
    final l10n = MmNrcLocalizations.of(context, widget.locale);
    return FormField<String>(
      key: _fieldKey,
      initialValue: _digits,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      validator: (value) => _validate(value, l10n),
      builder: (field) => style.isCupertino
          ? _cupertino(style, l10n, field.errorText)
          : _material(style, l10n, field.errorText),
    );
  }

  bool get _canClear =>
      widget.showClearButton &&
      widget.enabled &&
      !widget.readOnly &&
      _controller.text.isNotEmpty;

  List<TextInputFormatter> _formatters(MmNrcLocale locale) => [
    FilteringTextInputFormatter.allow(RegExp('[0-9၀-၉]')),
    LengthLimitingTextInputFormatter(MmNrcParser.numberLength),
    _DigitScriptFormatter(locale),
  ];

  Widget _material(
    MmNrcStyle style,
    MmNrcLocalizations l10n,
    String? errorText,
  ) {
    final suffix = <Widget>[
      ?widget.decoration.suffixIcon,
      if (_canClear)
        IconButton(
          tooltip: l10n.clearTooltip,
          icon: const Icon(Icons.clear),
          onPressed: _clear,
        ),
    ];
    final label = widget.decoration.labelText ?? l10n.numberLabel;
    final field = TextField(
      controller: _controller,
      focusNode: _focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.number,
      textInputAction: widget.textInputAction,
      inputFormatters: _formatters(l10n.locale),
      style: style.textStyle,
      cursorColor: style.primaryColor,
      onChanged: _onTextChanged,
      onSubmitted: (_) => widget.onSubmitted?.call(_digits),
      decoration: materialDecoration(
        style: style,
        decoration: widget.decoration,
        label: style.labelsAbove ? null : label,
        hint: widget.decoration.hintText ?? l10n.numberHint,
        errorText: errorText,
        suffix: suffix.isEmpty
            ? null
            : Row(mainAxisSize: MainAxisSize.min, children: suffix),
      ),
    );
    if (!style.labelsAbove) return field;
    return labelAbove(
      style: style,
      label: label,
      hasError: (widget.decoration.errorText ?? errorText) != null,
      enabled: widget.enabled,
      child: field,
    );
  }

  Widget _cupertino(
    MmNrcStyle style,
    MmNrcLocalizations l10n,
    String? errorText,
  ) {
    return CupertinoFieldShell(
      style: style,
      decoration: widget.decoration,
      label: l10n.numberLabel,
      errorText: errorText,
      focused: _focusNode.hasFocus,
      enabled: widget.enabled,
      child: CupertinoTextField.borderless(
        controller: _controller,
        focusNode: _focusNode,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        keyboardType: TextInputType.number,
        textInputAction: widget.textInputAction,
        inputFormatters: _formatters(l10n.locale),
        style: style.textStyle,
        cursorColor: style.primaryColor,
        placeholder: widget.decoration.hintText ?? l10n.numberHint,
        placeholderStyle: style.hintStyle,
        padding:
            widget.decoration.contentPadding ??
            densePadding(style.density, base: 12),
        onChanged: _onTextChanged,
        onSubmitted: (_) => widget.onSubmitted?.call(_digits),
        prefix: widget.decoration.prefixIcon,
        suffix: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ?widget.decoration.suffixIcon,
            if (_canClear)
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(32, 32),
                onPressed: _clear,
                child: Semantics(
                  label: l10n.clearTooltip,
                  child: Icon(
                    CupertinoIcons.clear_thick_circled,
                    size: 18,
                    color: style.hintStyle.color,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Converts typed digits to the display script of [locale].
class _DigitScriptFormatter extends TextInputFormatter {
  const _DigitScriptFormatter(this.locale);

  final MmNrcLocale locale;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = locale == MmNrcLocale.myanmar
        ? MmNrcNormalizer.toMyanmarDigits(newValue.text)
        : MmNrcNormalizer.toEnglishDigits(newValue.text);
    // Digit conversion maps one code unit to one, so offsets stay valid.
    return newValue.copyWith(text: text);
  }
}
