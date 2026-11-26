import 'package:flutter/material.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

import 'code_block.dart';
import 'showcase_settings.dart';

/// Live customization controls for the showcase.
class ControlsPanel extends StatelessWidget {
  const ControlsPanel({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final ShowcaseSettings settings;
  final ValueChanged<ShowcaseSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = settings;
    final text = Theme.of(context).textTheme;
    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(title, style: text.titleSmall),
    );
    Widget segmented<T>(Map<T, String> options, T value, ValueChanged<T> set) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<T>(
              showSelectedIcon: false,
              segments: [
                for (final e in options.entries)
                  ButtonSegment(value: e.key, label: Text(e.value)),
              ],
              selected: {value},
              onSelectionChanged: (v) => set(v.first),
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        section('Platform'),
        segmented(
          const {
            MmNrcPlatform.auto: 'Auto',
            MmNrcPlatform.material: 'Material',
            MmNrcPlatform.cupertino: 'Cupertino',
          },
          s.platform,
          (v) => onChanged(s.copyWith(platform: v)),
        ),
        SwitchListTile(
          title: const Text('Compare side by side'),
          subtitle: const Text('Material and Cupertino together'),
          value: s.compare,
          onChanged: (v) => onChanged(s.copyWith(compare: v)),
        ),
        section('Theme'),
        segmented(
          const {ThemeMode.light: 'Light', ThemeMode.dark: 'Dark'},
          s.themeMode,
          (v) => onChanged(s.copyWith(themeMode: v)),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            children: [
              for (final e in ShowcaseSettings.seeds.entries)
                Tooltip(
                  message: e.key,
                  child: ChoiceChip(
                    label: const SizedBox.shrink(),
                    labelPadding: EdgeInsets.zero,
                    avatar: CircleAvatar(backgroundColor: e.value, radius: 10),
                    selected: s.seedColor == e.value,
                    onSelected: (_) =>
                        onChanged(s.copyWith(seedColor: e.value)),
                  ),
                ),
            ],
          ),
        ),
        section('Language'),
        segmented(
          const {MmNrcLocale.english: 'English', MmNrcLocale.myanmar: 'မြန်မာ'},
          s.locale,
          (v) => onChanged(s.copyWith(locale: v)),
        ),
        section('Shape and density'),
        ListTile(
          title: const Text('Corner radius'),
          trailing: Text('${s.borderRadius.round()}'),
        ),
        Slider(
          value: s.borderRadius,
          max: 24,
          divisions: 12,
          label: '${s.borderRadius.round()}',
          onChanged: (v) => onChanged(s.copyWith(borderRadius: v)),
        ),
        SwitchListTile(
          title: const Text('Filled fields'),
          value: s.filled,
          onChanged: (v) => onChanged(s.copyWith(filled: v)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Wrap(
            spacing: 8,
            children: [
              for (final e in ShowcaseSettings.densities.entries)
                ChoiceChip(
                  label: Text(e.key),
                  selected: s.density == e.value,
                  onSelected: (_) => onChanged(s.copyWith(density: e.value)),
                ),
            ],
          ),
        ),
        section('Labels (Material)'),
        segmented(
          const {
            MmNrcLabelPlacement.auto: 'Auto',
            MmNrcLabelPlacement.floating: 'Floating',
            MmNrcLabelPlacement.above: 'Above',
          },
          s.labelPlacement,
          (v) => onChanged(s.copyWith(labelPlacement: v)),
        ),
        section('State'),
        SwitchListTile(
          title: const Text('Show errors'),
          value: s.showErrors,
          onChanged: (v) => onChanged(s.copyWith(showErrors: v)),
        ),
        SwitchListTile(
          title: const Text('Disabled'),
          value: !s.enabled,
          onChanged: (v) => onChanged(s.copyWith(enabled: !v)),
        ),
        SwitchListTile(
          title: const Text('Read-only'),
          value: s.readOnly,
          onChanged: (v) => onChanged(s.copyWith(readOnly: v)),
        ),
        section('Theme setup code'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: CodeBlock(code: s.themeCode),
        ),
      ],
    );
  }
}
