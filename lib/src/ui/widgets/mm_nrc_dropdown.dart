import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/mm_nrc_locale.dart';
import '../../core/mm_nrc_normalizer.dart';
import '../adaptive/mm_nrc_adaptive.dart';
import '../localization/mm_nrc_localizations.dart';
import '../theme/mm_nrc_style.dart';
import '../theme/mm_nrc_theme_data.dart';
import 'mm_nrc_decoration.dart';

/// Builds a custom row for [item] in an [MmNrcDropdown] list.
typedef MmNrcItemBuilder<T> =
    Widget Function(BuildContext context, T item, bool selected);

/// An adaptive single-choice selector, used for states, townships and NRC
/// types.
///
/// * Material: a Material 3 [DropdownMenu]; with [showSearch] the user can
///   type to filter, and the menu supports arrow keys, Enter and Escape.
/// * Cupertino: a field that opens a searchable list, as a bottom modal on
///   phones and a centered dialog on wider screens.
///
/// Search ignores case, spacing, and the `၀`/`ဝ` difference.
class MmNrcDropdown<T> extends StatefulWidget {
  /// Creates a selector over [items].
  const MmNrcDropdown({
    super.key,
    required this.items,
    required this.itemLabel,
    this.value,
    this.onChanged,
    this.itemSearchText,
    this.itemBuilder,
    this.showSearch = true,
    this.isLoading = false,
    this.emptyText,
    this.decoration = const MmNrcDecoration(),
    this.theme,
    this.locale,
    this.enabled = true,
    this.readOnly = false,
    this.errorText,
    this.focusNode,
    this.menuMaxHeight = 360,
  });

  /// The choices.
  final List<T> items;

  /// Text shown in the field for the selected item.
  final String Function(T item) itemLabel;

  /// The selected item, or null.
  final T? value;

  /// Called when the user selects an item.
  final ValueChanged<T?>? onChanged;

  /// Text matched by search. Defaults to [itemLabel].
  final String Function(T item)? itemSearchText;

  /// Custom list row. Defaults to the [itemLabel] text.
  final MmNrcItemBuilder<T>? itemBuilder;

  /// Whether the user can type to filter items.
  final bool showSearch;

  /// Shows a progress indicator and blocks selection.
  final bool isLoading;

  /// Shown when [items] is empty or a search has no matches. Defaults to
  /// the localized "No results".
  final String? emptyText;

  /// Label, hint, icons and shape overrides.
  final MmNrcDecoration decoration;

  /// Style overrides for this widget only.
  final MmNrcThemeData? theme;

  /// Language for built-in texts. Defaults to the inherited locale.
  final MmNrcLocale? locale;

  /// Whether the selector accepts interaction.
  final bool enabled;

  /// Shows the value without allowing changes, styled as enabled.
  final bool readOnly;

  /// Error shown below the field.
  final String? errorText;

  /// Focus node for the field.
  final FocusNode? focusNode;

  /// Maximum height of the open menu (Material).
  final double menuMaxHeight;

  @override
  State<MmNrcDropdown<T>> createState() => _MmNrcDropdownState<T>();
}

class _MmNrcDropdownState<T> extends State<MmNrcDropdown<T>> {
  static const _emptyIndex = -1;
  final _textController = TextEditingController();

  int? get _selectedIndex {
    final value = widget.value;
    if (value == null) return null;
    final index = widget.items.indexOf(value);
    return index < 0 ? null : index;
  }

  String get _selectedLabel =>
      widget.value == null ? '' : widget.itemLabel(widget.value as T);

  @override
  void initState() {
    super.initState();
    _textController.text = _selectedLabel;
  }

  @override
  void didUpdateWidget(MmNrcDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final label = _selectedLabel;
    if (_textController.text != label &&
        (oldWidget.value != widget.value || oldWidget.items != widget.items)) {
      _textController.text = label;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  bool get _interactive =>
      widget.enabled &&
      !widget.readOnly &&
      !widget.isLoading &&
      widget.onChanged != null;

  String _searchText(T item) =>
      (widget.itemSearchText ?? widget.itemLabel)(item);

  bool _matches(T item, String query) => MmNrcNormalizer.key(
    _searchText(item),
  ).contains(MmNrcNormalizer.key(query));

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
    if (widget.readOnly) return _readOnly(style, l10n);
    return style.isCupertino ? _cupertino(style, l10n) : _material(style, l10n);
  }

  Widget? _progress(MmNrcStyle style) => widget.isLoading
      ? Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox.square(
            dimension: 20,
            child: style.isCupertino
                ? const CupertinoActivityIndicator()
                : CircularProgressIndicator(
                    strokeWidth: 2,
                    color: style.primaryColor,
                  ),
          ),
        )
      : null;

  Widget _readOnly(MmNrcStyle style, MmNrcLocalizations l10n) {
    final text = Text(
      widget.value == null ? '' : _selectedLabel,
      style: style.textStyle,
    );
    if (style.isCupertino) {
      return CupertinoFieldShell(
        style: style,
        decoration: widget.decoration,
        errorText: widget.errorText,
        child: Padding(
          padding:
              widget.decoration.contentPadding ??
              densePadding(style.density, base: 12),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: text,
          ),
        ),
      );
    }
    final decorator = InputDecorator(
      isEmpty: widget.value == null,
      decoration: materialDecoration(
        style: style,
        decoration: widget.decoration,
        label: style.labelsAbove ? null : widget.decoration.labelText,
        errorText: widget.errorText,
      ),
      child: text,
    );
    return style.labelsAbove
        ? labelAbove(
            style: style,
            label: widget.decoration.labelText,
            hasError: widget.errorText != null,
            child: decorator,
          )
        : decorator;
  }

  // ---------------------------------------------------------------------------
  // Material

  List<DropdownMenuEntry<int>> _filter(
    List<DropdownMenuEntry<int>> entries,
    String query,
  ) {
    final real = entries.where((e) => e.value != _emptyIndex);
    // Showing the full list when the text equals the selection lets users
    // reopen the menu and pick something else.
    if (query.isEmpty || query == _selectedLabel) {
      return real.isEmpty ? entries : real.toList();
    }
    final matches = real
        .where((e) => _matches(widget.items[e.value], query))
        .toList();
    return matches.isEmpty
        ? entries.where((e) => e.value == _emptyIndex).toList()
        : matches;
  }

  int? _search(List<DropdownMenuEntry<int>> entries, String query) {
    if (query.isEmpty) return null;
    final index = entries.indexWhere(
      (e) => e.value != _emptyIndex && _matches(widget.items[e.value], query),
    );
    return index < 0 ? null : index;
  }

  Widget _material(MmNrcStyle style, MmNrcLocalizations l10n) {
    final emptyText = widget.emptyText ?? l10n.noResults;
    final entries = [
      for (var i = 0; i < widget.items.length; i++)
        DropdownMenuEntry<int>(
          value: i,
          label: widget.itemLabel(widget.items[i]),
          labelWidget: widget.itemBuilder == null
              ? null
              : Builder(
                  builder: (context) => widget.itemBuilder!(
                    context,
                    widget.items[i],
                    i == _selectedIndex,
                  ),
                ),
          style: MenuItemButton.styleFrom(textStyle: style.itemTextStyle),
        ),
      if (widget.showSearch || widget.items.isEmpty)
        DropdownMenuEntry<int>(
          value: _emptyIndex,
          label: emptyText,
          enabled: false,
        ),
    ];
    final decoration = materialDecoration(
      style: style,
      decoration: widget.decoration,
      label: style.labelsAbove ? null : widget.decoration.labelText,
      hint: widget.decoration.hintText,
      errorText: widget.errorText,
    );
    final menu = LayoutBuilder(
      builder: (context, constraints) => DropdownMenu<int>(
        key: ValueKey(widget.items.length),
        controller: _textController,
        focusNode: widget.focusNode,
        width: constraints.maxWidth.isFinite ? constraints.maxWidth : null,
        menuHeight: widget.menuMaxHeight,
        enabled: _interactive,
        initialSelection: _selectedIndex,
        enableFilter: widget.showSearch,
        enableSearch: widget.showSearch,
        requestFocusOnTap: widget.showSearch,
        // DropdownMenu asserts these are null when filtering is off.
        filterCallback: widget.showSearch ? _filter : null,
        searchCallback: widget.showSearch ? _search : null,
        label: decoration.labelText == null
            ? null
            : Text(
                decoration.labelText!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
        hintText: decoration.hintText,
        helperText: decoration.helperText,
        errorText: decoration.errorText,
        leadingIcon: decoration.prefixIcon,
        trailingIcon: _progress(style),
        textStyle: style.textStyle,
        inputDecorationTheme: InputDecorationTheme(
          labelStyle: decoration.labelStyle,
          floatingLabelStyle: decoration.floatingLabelStyle,
          hintStyle: decoration.hintStyle,
          errorStyle: decoration.errorStyle,
          filled: decoration.filled ?? false,
          fillColor: decoration.fillColor,
          isDense: decoration.isDense ?? false,
          contentPadding: decoration.contentPadding,
          border: decoration.border,
          enabledBorder: decoration.enabledBorder,
          focusedBorder: decoration.focusedBorder,
          errorBorder: decoration.errorBorder,
          focusedErrorBorder: decoration.focusedErrorBorder,
          disabledBorder: decoration.disabledBorder,
        ),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(style.backgroundColor),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: style.borderRadius),
          ),
        ),
        dropdownMenuEntries: entries,
        onSelected: (index) {
          if (index == null || index == _emptyIndex) return;
          widget.onChanged?.call(widget.items[index]);
        },
      ),
    );
    if (!style.labelsAbove) return menu;
    return labelAbove(
      style: style,
      label: widget.decoration.labelText,
      hasError: (widget.decoration.errorText ?? widget.errorText) != null,
      enabled: _interactive,
      child: menu,
    );
  }

  // ---------------------------------------------------------------------------
  // Cupertino

  Widget _cupertino(MmNrcStyle style, MmNrcLocalizations l10n) {
    final hasValue = widget.value != null;
    final field = Padding(
      padding:
          widget.decoration.contentPadding ??
          densePadding(style.density, base: 12),
      child: Row(
        children: [
          if (widget.decoration.prefixIcon != null) ...[
            widget.decoration.prefixIcon!,
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              hasValue ? _selectedLabel : (widget.decoration.hintText ?? ''),
              style: hasValue ? style.textStyle : style.hintStyle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          _progress(style) ??
              Icon(
                CupertinoIcons.chevron_down,
                size: 16,
                color: _interactive
                    ? style.hintStyle.color
                    : style.disabledColor,
              ),
        ],
      ),
    );
    return Semantics(
      button: true,
      enabled: _interactive,
      value: _selectedLabel,
      label: widget.decoration.labelText,
      child: FocusableActionDetector(
        enabled: _interactive,
        focusNode: widget.focusNode,
        mouseCursor: _interactive
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _openCupertinoList(style, l10n);
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _interactive ? () => _openCupertinoList(style, l10n) : null,
          child: CupertinoFieldShell(
            style: style,
            decoration: widget.decoration,
            errorText: widget.errorText,
            enabled: _interactive,
            child: field,
          ),
        ),
      ),
    );
  }

  Future<void> _openCupertinoList(
    MmNrcStyle style,
    MmNrcLocalizations l10n,
  ) async {
    final picked = await showMmNrcModal<_Picked<T>>(
      context: context,
      style: style,
      builder: (context) => _CupertinoList<T>(
        items: widget.items,
        selected: widget.value,
        title: widget.decoration.labelText,
        itemLabel: widget.itemLabel,
        itemBuilder: widget.itemBuilder,
        matches: _matches,
        showSearch: widget.showSearch,
        emptyText: widget.emptyText ?? l10n.noResults,
        style: style,
        l10n: l10n,
      ),
    );
    if (picked != null && mounted) widget.onChanged?.call(picked.item);
  }
}

/// Wraps a selection so that "dismissed" (null) differs from picking.
class _Picked<T> {
  const _Picked(this.item);
  final T item;
}

class _CupertinoList<T> extends StatefulWidget {
  const _CupertinoList({
    required this.items,
    required this.selected,
    required this.title,
    required this.itemLabel,
    required this.itemBuilder,
    required this.matches,
    required this.showSearch,
    required this.emptyText,
    required this.style,
    required this.l10n,
  });

  final List<T> items;
  final T? selected;
  final String? title;
  final String Function(T) itemLabel;
  final MmNrcItemBuilder<T>? itemBuilder;
  final bool Function(T item, String query) matches;
  final bool showSearch;
  final String emptyText;
  final MmNrcStyle style;
  final MmNrcLocalizations l10n;

  @override
  State<_CupertinoList<T>> createState() => _CupertinoListState<T>();
}

class _CupertinoListState<T> extends State<_CupertinoList<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final visible = _query.isEmpty
        ? widget.items
        : widget.items.where((i) => widget.matches(i, _query)).toList();
    return CupertinoTheme(
      data: CupertinoTheme.of(
        context,
      ).copyWith(primaryColor: style.primaryColor),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title ?? '',
                    style: style.textStyle.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(widget.l10n.cancelLabel),
                ),
              ],
            ),
          ),
          if (widget.showSearch)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: CupertinoSearchTextField(
                autofocus: !isCompactWidth(context),
                placeholder: widget.l10n.searchHint,
                onChanged: (q) => setState(() => _query = q),
              ),
            ),
          Expanded(
            child: visible.isEmpty
                ? Center(child: Text(widget.emptyText, style: style.hintStyle))
                : ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, i) {
                      final item = visible[i];
                      final selected = item == widget.selected;
                      return SelectableTile(
                        style: style,
                        selected: selected,
                        onTap: () =>
                            Navigator.of(context).pop(_Picked<T>(item)),
                        child: widget.itemBuilder != null
                            ? widget.itemBuilder!(context, item, selected)
                            : Text(
                                widget.itemLabel(item),
                                style: style.itemTextStyle,
                              ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
