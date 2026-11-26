import 'package:flutter/material.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

import 'code_block.dart';
import 'controls_panel.dart';
import 'demos.dart';
import 'showcase_settings.dart';

void main() => runApp(const ShowcaseApp());

/// Adaptive widget showcase for package:mm_nrc.
class ShowcaseApp extends StatefulWidget {
  const ShowcaseApp({
    super.key,
    this.initialSettings = const ShowcaseSettings(),
    this.themeOverride,
  });

  /// Settings the showcase starts with.
  final ShowcaseSettings initialSettings;

  /// Adjusts the generated light and dark themes (used for screenshots).
  final ThemeData Function(ThemeData theme)? themeOverride;

  @override
  State<ShowcaseApp> createState() => _ShowcaseAppState();
}

class _ShowcaseAppState extends State<ShowcaseApp> {
  late ShowcaseSettings _settings = widget.initialSettings;

  ThemeData _theme(Brightness brightness) {
    final theme = _settings.theme(brightness);
    return widget.themeOverride?.call(theme) ?? theme;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'mm_nrc showcase',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _settings.themeMode,
      // The NRC theme wraps the whole app, so dialogs and sheets opened by
      // the widgets inherit it too.
      builder: (context, child) => MmNrcTheme(
        platform: _settings.platform,
        locale: _settings.locale,
        data: _settings.nrcTheme,
        child: child!,
      ),
      home: ShowcaseHome(
        settings: _settings,
        onSettingsChanged: (s) => setState(() => _settings = s),
      ),
    );
  }
}

class ShowcaseHome extends StatefulWidget {
  const ShowcaseHome({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ShowcaseSettings settings;
  final ValueChanged<ShowcaseSettings> onSettingsChanged;

  @override
  State<ShowcaseHome> createState() => _ShowcaseHomeState();
}

class _ShowcaseHomeState extends State<ShowcaseHome> {
  int _selected = 0;

  static const _wide = 1180.0;
  static const _medium = 760.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final showCatalog = width >= _medium;
    final showControls = width >= _wide;
    final controls = ControlsPanel(
      settings: widget.settings,
      onChanged: widget.onSettingsChanged,
    );
    final catalog = _Catalog(
      selected: _selected,
      onSelected: (i) {
        setState(() => _selected = i);
        if (!showCatalog) Navigator.of(context).maybePop();
      },
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('mm_nrc widget showcase'),
        actions: [
          if (!showControls)
            Builder(
              builder: (context) => IconButton(
                tooltip: 'Customize',
                icon: const Icon(Icons.tune),
                onPressed: () => Scaffold.of(context).openEndDrawer(),
              ),
            ),
        ],
      ),
      drawer: showCatalog ? null : Drawer(child: SafeArea(child: catalog)),
      endDrawer: showControls
          ? null
          : Drawer(width: 340, child: SafeArea(child: controls)),
      body: Row(
        children: [
          if (showCatalog) ...[
            SizedBox(width: 240, child: catalog),
            const VerticalDivider(width: 1),
          ],
          Expanded(
            child: _DemoPage(
              key: ValueKey(_selected),
              demo: demos[_selected],
              settings: widget.settings,
            ),
          ),
          if (showControls) ...[
            const VerticalDivider(width: 1),
            SizedBox(width: 340, child: controls),
          ],
        ],
      ),
    );
  }
}

class _Catalog extends StatelessWidget {
  const _Catalog({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final (i, demo) in demos.indexed)
          ListTile(
            leading: Icon(demo.icon),
            title: Text(demo.title),
            selected: i == selected,
            onTap: () => onSelected(i),
          ),
      ],
    );
  }
}

class _DemoPage extends StatelessWidget {
  const _DemoPage({super.key, required this.demo, required this.settings});

  final Demo demo;
  final ShowcaseSettings settings;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(demo.title, style: text.headlineSmall),
                const SizedBox(height: 8),
                Text(demo.description, style: text.bodyMedium),
                const SizedBox(height: 24),
                _Preview(demo: demo, settings: settings),
                const SizedBox(height: 24),
                Text('Usage', style: text.titleMedium),
                const SizedBox(height: 8),
                CodeBlock(code: demo.code),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The live preview, or Material and Cupertino side by side.
class _Preview extends StatelessWidget {
  const _Preview({required this.demo, required this.settings});

  final Demo demo;
  final ShowcaseSettings settings;

  @override
  Widget build(BuildContext context) {
    Widget panel(String? title, MmNrcPlatform? platform) => Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(title, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 16),
            ],
            MmNrcTheme.merge(
              platform: platform,
              // A fresh key keeps each panel's demo state separate.
              child: KeyedSubtree(
                key: ValueKey(platform),
                child: demo.builder(settings),
              ),
            ),
          ],
        ),
      ),
    );

    if (!settings.compare) return panel(null, null);
    final material = panel('Material', MmNrcPlatform.material);
    final cupertino = panel('Cupertino', MmNrcPlatform.cupertino);
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= 720
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: material),
                const SizedBox(width: 16),
                Expanded(child: cupertino),
              ],
            )
          : Column(children: [material, const SizedBox(height: 16), cupertino]),
    );
  }
}
