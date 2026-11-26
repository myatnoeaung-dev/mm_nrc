import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/mm_nrc_locale.dart';
import '../../core/mm_nrc_value.dart';
import '../localization/mm_nrc_localizations.dart';
import '../theme/mm_nrc_style.dart';
import '../theme/mm_nrc_theme_data.dart';
import 'mm_nrc_display.dart';

/// Arrangement of the rows in an [MmNrcCard].
enum MmNrcCardLayout {
  /// One label/value row per part.
  list,

  /// Parts in a two-column grid.
  grid,
}

/// Builds one part of an [MmNrcCard].
typedef MmNrcCardRowBuilder =
    Widget Function(
      BuildContext context,
      String label,
      String value,
      MmNrcStyle style,
    );

/// Builds the header of an [MmNrcCard].
typedef MmNrcCardHeaderBuilder =
    Widget Function(BuildContext context, MmNrcValue value, MmNrcStyle style);

/// A card showing an NRC and each of its parts: state, township, type and
/// number.
///
/// Uses a Material [Card] or a Cupertino grouped surface. When [layout] is
/// null the card picks [MmNrcCardLayout.grid] when at least
/// [gridMinWidth] wide and [MmNrcCardLayout.list] otherwise.
class MmNrcCard extends StatelessWidget {
  /// Creates an NRC card.
  const MmNrcCard({
    super.key,
    required this.value,
    this.layout,
    this.locale,
    this.localizations,
    this.theme,
    this.showHeader = true,
    this.copyable = true,
    this.headerBuilder,
    this.rowBuilder,
    this.padding,
    this.onTap,
    this.gridMinWidth = 420,
  });

  /// The NRC to show.
  final MmNrcValue value;

  /// Row arrangement; responsive when null.
  final MmNrcCardLayout? layout;

  /// Script for labels, names and digits.
  final MmNrcLocale? locale;

  /// Custom labels and names.
  final MmNrcLocalizations? localizations;

  /// Style overrides.
  final MmNrcThemeData? theme;

  /// Whether to show the formatted NRC at the top.
  final bool showHeader;

  /// Whether the default header has a copy button.
  final bool copyable;

  /// Replaces the default header.
  final MmNrcCardHeaderBuilder? headerBuilder;

  /// Replaces the default label/value rows.
  final MmNrcCardRowBuilder? rowBuilder;

  /// Inner padding. Defaults to the theme spacing plus 4 on every side.
  final EdgeInsetsGeometry? padding;

  /// Makes the card tappable.
  final VoidCallback? onTap;

  /// Minimum width for the responsive grid layout.
  final double gridMinWidth;

  @override
  Widget build(BuildContext context) {
    final style = MmNrcStyle.of(context, theme);
    final l10n = localizations ?? MmNrcLocalizations.of(context, locale);
    final parts = <(String, String)>[
      (
        l10n.stateLabel,
        '${l10n.stateNumber(value.state)}  ${l10n.stateName(value.state)}',
      ),
      (
        l10n.townshipLabel,
        '${l10n.townshipShort(value.township)}  '
            '${l10n.townshipName(value.township)}',
      ),
      (l10n.typeLabel, l10n.typeName(value.type)),
      (l10n.numberLabel, l10n.digits(value.number)),
    ];

    Widget row((String, String) part) =>
        rowBuilder?.call(context, part.$1, part.$2, style) ??
        _DefaultRow(label: part.$1, value: part.$2, style: style);

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final effective =
            layout ??
            (constraints.maxWidth >= gridMinWidth
                ? MmNrcCardLayout.grid
                : MmNrcCardLayout.list);
        final gap = SizedBox(height: style.spacing, width: style.spacing);
        final lines = <Widget>[];
        if (effective == MmNrcCardLayout.list) {
          lines.addAll(parts.map(row));
        } else {
          for (var i = 0; i < parts.length; i += 2) {
            lines.add(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: row(parts[i])),
                  gap,
                  Expanded(
                    child: i + 1 < parts.length
                        ? row(parts[i + 1])
                        : const SizedBox(),
                  ),
                ],
              ),
            );
          }
        }
        final rows = <Widget>[
          for (final (i, line) in lines.indexed) ...[if (i > 0) gap, line],
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showHeader) ...[
              headerBuilder?.call(context, value, style) ??
                  MmNrcDisplay(
                    value: value,
                    locale: l10n.locale,
                    localizations: localizations,
                    theme: theme,
                    copyable: copyable,
                    style: TextStyle(
                      fontSize: (style.textStyle.fontSize ?? 16) + 4,
                    ),
                  ),
              Divider(
                height: style.spacing * 2,
                color: style.borderColor.withValues(alpha: 0.5),
              ),
            ],
            ...rows,
          ],
        );
      },
    );

    final inner = Padding(
      padding: padding ?? EdgeInsets.all(style.spacing + 4),
      child: content,
    );
    final radius = style.borderRadius + BorderRadius.circular(8);
    if (style.isCupertino) {
      final surface = DecoratedBox(
        decoration: BoxDecoration(
          color: CupertinoDynamicColor.resolve(
            CupertinoColors.secondarySystemGroupedBackground,
            context,
          ),
          borderRadius: radius,
          border: Border.all(color: style.borderColor.withValues(alpha: 0.4)),
        ),
        child: inner,
      );
      return onTap == null
          ? surface
          : GestureDetector(onTap: onTap, child: surface);
    }
    return Card(
      shape: RoundedRectangleBorder(borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? inner : InkWell(onTap: onTap, child: inner),
    );
  }
}

class _DefaultRow extends StatelessWidget {
  const _DefaultRow({
    required this.label,
    required this.value,
    required this.style,
  });

  final String label;
  final String value;
  final MmNrcStyle style;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: style.labelStyle.copyWith(fontSize: style.errorStyle.fontSize),
        ),
        const SizedBox(height: 2),
        Text(value, style: style.textStyle),
      ],
    );
  }
}
