import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/mm_nrc_locale.dart';
import '../../core/mm_nrc_value.dart';
import '../localization/mm_nrc_localizations.dart';
import '../theme/mm_nrc_style.dart';
import '../theme/mm_nrc_theme_data.dart';

/// How much an [MmNrcDisplay] shows.
enum MmNrcDisplayLayout {
  /// The formatted NRC on one line.
  compact,

  /// The formatted NRC with the township and state names below.
  expanded,
}

/// Shows a formatted NRC, optionally with a copy button.
///
/// ```dart
/// MmNrcDisplay(value: nrc, locale: MmNrcLocale.myanmar, copyable: true)
/// ```
class MmNrcDisplay extends StatefulWidget {
  /// Creates an NRC display.
  const MmNrcDisplay({
    super.key,
    required this.value,
    this.layout = MmNrcDisplayLayout.compact,
    this.locale,
    this.localizations,
    this.theme,
    this.style,
    this.secondaryStyle,
    this.copyable = false,
    this.onCopied,
  });

  /// The NRC to show.
  final MmNrcValue value;

  /// Compact or expanded.
  final MmNrcDisplayLayout layout;

  /// Script for the NRC and names. Defaults to the inherited locale.
  final MmNrcLocale? locale;

  /// Custom labels and names.
  final MmNrcLocalizations? localizations;

  /// Style overrides.
  final MmNrcThemeData? theme;

  /// Style for the NRC text, merged over the inherited text style.
  final TextStyle? style;

  /// Style for the names line in [MmNrcDisplayLayout.expanded], merged over
  /// the inherited label style.
  final TextStyle? secondaryStyle;

  /// Whether to show a button that copies the formatted NRC.
  final bool copyable;

  /// Called with the copied text.
  final ValueChanged<String>? onCopied;

  @override
  State<MmNrcDisplay> createState() => _MmNrcDisplayState();
}

class _MmNrcDisplayState extends State<MmNrcDisplay> {
  Timer? _copiedTimer;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    widget.onCopied?.call(text);
    _copiedTimer?.cancel();
    setState(() {
      _copiedTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) setState(() => _copiedTimer = null);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final style = MmNrcStyle.of(context, widget.theme);
    final l10n =
        widget.localizations ?? MmNrcLocalizations.of(context, widget.locale);
    final value = widget.value;
    final text = value.format(locale: l10n.locale);
    final copied = _copiedTimer != null;

    final textStyle = style.textStyle
        .copyWith(fontWeight: FontWeight.w600)
        .merge(widget.style);
    final main = SelectableText(
      text,
      // Cupertino text styles do not inherit and omit textBaseline, which
      // SelectableText requires for non-inheriting styles.
      style: textStyle.textBaseline == null
          ? textStyle.copyWith(textBaseline: TextBaseline.alphabetic)
          : textStyle,
    );
    Widget? copyButton;
    if (widget.copyable) {
      final tooltip = copied ? l10n.copiedMessage : l10n.copyTooltip;
      copyButton = style.isCupertino
          ? CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(32, 32),
              onPressed: () => _copy(text),
              child: Semantics(
                label: tooltip,
                child: Icon(
                  copied ? CupertinoIcons.checkmark : CupertinoIcons.doc_on_doc,
                  size: 18,
                  color: style.primaryColor,
                ),
              ),
            )
          : IconButton(
              tooltip: tooltip,
              visualDensity: VisualDensity.compact,
              color: style.primaryColor,
              icon: Icon(copied ? Icons.check : Icons.copy, size: 18),
              onPressed: () => _copy(text),
            );
    }
    final firstLine = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: main),
        ?copyButton,
      ],
    );
    if (widget.layout == MmNrcDisplayLayout.compact) return firstLine;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        firstLine,
        const SizedBox(height: 2),
        Text(
          '${l10n.townshipName(value.township)}, '
          '${l10n.stateName(value.state)}',
          style: style.labelStyle
              .copyWith(fontSize: style.errorStyle.fontSize)
              .merge(widget.secondaryStyle),
        ),
      ],
    );
  }
}
