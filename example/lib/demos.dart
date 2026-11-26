import 'package:flutter/material.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

import 'showcase_settings.dart';

/// One entry in the widget catalog.
class Demo {
  const Demo({
    required this.title,
    required this.description,
    required this.icon,
    required this.code,
    required this.builder,
  });

  final String title;
  final String description;
  final IconData icon;
  final String code;
  final Widget Function(ShowcaseSettings settings) builder;
}

final sampleNrc = MmNrcValue.parse('12/LAMANA(N)123456');

final demos = <Demo>[
  Demo(
    title: 'NRC form field',
    description:
        'The complete entry experience: state/region, township, NRC type and '
        'number. Integrates with Form, validates each part, and lays out in '
        'one row on wide screens or two on phones.',
    icon: Icons.badge_outlined,
    builder: (s) => _FormFieldDemo(settings: s),
    code: '''
final formKey = GlobalKey<FormState>();

Form(
  key: formKey,
  child: MmNrcFormField(
    decoration: const MmNrcDecoration(labelText: 'NRC'),
    onChanged: (MmNrcValue? value) {
      // null until every part is valid
      debugPrint(value?.format());
    },
  ),
);

// Later:
if (formKey.currentState!.validate()) { /* ... */ }''',
  ),
  Demo(
    title: 'NRC number input',
    description:
        'Registration number only. Accepts ASCII or Myanmar digits, limits '
        'input to six, shows the active script, and reports ASCII digits.',
    icon: Icons.pin_outlined,
    builder: (s) => _InputDemo(settings: s),
    code: '''
MmNrcInput(
  validateNumber: true,
  autovalidateMode: AutovalidateMode.onUserInteraction,
  onChanged: (String digits) => debugPrint(digits), // always ASCII
)''',
  ),
  Demo(
    title: 'Township dropdown',
    description:
        'MmNrcDropdown with search. Material uses DropdownMenu (type to '
        'filter, arrow keys, Enter); Cupertino opens a searchable list. '
        'Search ignores case and the ၀/ဝ difference.',
    icon: Icons.location_city_outlined,
    builder: (s) => _TownshipDemo(settings: s),
    code: '''
final l10n = MmNrcLocalizations.of(context);

MmNrcDropdown<Township>(
  items: MmNrcData.townshipsByStateCode('12'),
  value: township,
  itemLabel: l10n.townshipShort,
  itemSearchText: (t) => '\${t.short.en} \${t.short.mm} \${t.name.en} \${t.name.mm}',
  itemBuilder: (context, t, selected) =>
      Text('\${l10n.townshipShort(t)}  \${l10n.townshipName(t)}'),
  decoration: MmNrcDecoration(labelText: l10n.townshipLabel),
  onChanged: (t) => setState(() => township = t),
)''',
  ),
  Demo(
    title: 'NRC type dropdown',
    description:
        'A short list without search: N, E, P, T, Y, S with their Myanmar '
        'names.',
    icon: Icons.category_outlined,
    builder: (s) => _TypeDemo(settings: s),
    code: '''
MmNrcDropdown<Types>(
  items: MmNrcData.types,
  value: type,
  showSearch: false,
  itemLabel: (t) => t.name.en,
  itemBuilder: (context, t, selected) => Text('\${t.name.en}  \${t.name.mm}'),
  onChanged: (t) => setState(() => type = t),
)''',
  ),
  Demo(
    title: 'NRC picker',
    description:
        'A complete selection flow returning a structured MmNrcValue. Bottom '
        'sheet or Cupertino modal on phones; centered dialog on tablets, '
        'desktop and wide web.',
    icon: Icons.touch_app_outlined,
    builder: (s) => _PickerDemo(settings: s),
    code: '''
final MmNrcValue? result = await MmNrcPicker.show(
  context: context,
  initialValue: current,
);
if (result != null) {
  debugPrint(result.township.name.en);
}''',
  ),
  Demo(
    title: 'NRC display',
    description:
        'Formatted NRC text in English or Myanmar, compact or with the '
        'township and state names, with an optional copy button.',
    icon: Icons.text_fields,
    builder: (s) => _DisplayDemo(settings: s),
    code: '''
MmNrcDisplay(
  value: MmNrcValue.parse('12/LAMANA(N)123456'),
  layout: MmNrcDisplayLayout.expanded,
  copyable: true,
)''',
  ),
  Demo(
    title: 'NRC card',
    description:
        'Every part of an NRC on a Material card or Cupertino surface. Uses '
        'a grid when there is room and a list otherwise; header and rows '
        'can be replaced with builders.',
    icon: Icons.credit_card,
    builder: (s) => _CardDemo(settings: s),
    code: '''
MmNrcCard(
  value: MmNrcValue.parse('12/LAMANA(N)123456'),
  layout: null, // responsive: grid when wide, list when narrow
  rowBuilder: (context, label, value, style) =>
      ListTile(title: Text(value), subtitle: Text(label)),
)''',
  ),
];

// -----------------------------------------------------------------------------

class _FormFieldDemo extends StatefulWidget {
  const _FormFieldDemo({required this.settings});
  final ShowcaseSettings settings;

  @override
  State<_FormFieldDemo> createState() => _FormFieldDemoState();
}

class _FormFieldDemoState extends State<_FormFieldDemo> {
  final _formKey = GlobalKey<FormState>();
  MmNrcValue? _value;

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    return Form(
      key: _formKey,
      autovalidateMode: s.showErrors
          ? AutovalidateMode.always
          : AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MmNrcFormField(
            enabled: s.enabled,
            readOnly: s.readOnly,
            initialValue: s.readOnly ? sampleNrc : null,
            decoration: const MmNrcDecoration(labelText: 'NRC'),
            onChanged: (value) => setState(() => _value = value),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () {
                  final ok = _formKey.currentState!.validate();
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          ok ? 'Valid: ${_value?.format()}' : 'Invalid',
                        ),
                      ),
                    );
                },
                child: const Text('Validate'),
              ),
              OutlinedButton(
                onPressed: () => _formKey.currentState!.reset(),
                child: const Text('Reset'),
              ),
            ],
          ),
          if (_value != null) ...[
            const SizedBox(height: 16),
            MmNrcDisplay(
              value: _value!,
              layout: MmNrcDisplayLayout.expanded,
              copyable: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _InputDemo extends StatefulWidget {
  const _InputDemo({required this.settings});
  final ShowcaseSettings settings;

  @override
  State<_InputDemo> createState() => _InputDemoState();
}

class _InputDemoState extends State<_InputDemo> {
  String _digits = '';

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: MmNrcInput(
            enabled: s.enabled,
            readOnly: s.readOnly,
            validateNumber: true,
            autovalidateMode: s.showErrors
                ? AutovalidateMode.always
                : AutovalidateMode.onUserInteraction,
            onChanged: (d) => setState(() => _digits = d),
          ),
        ),
        const SizedBox(height: 12),
        Text('onChanged (ASCII): "$_digits"'),
      ],
    );
  }
}

class _TownshipDemo extends StatefulWidget {
  const _TownshipDemo({required this.settings});
  final ShowcaseSettings settings;

  @override
  State<_TownshipDemo> createState() => _TownshipDemoState();
}

class _TownshipDemoState extends State<_TownshipDemo> {
  StateDivision? _state = MmNrcData.stateByNumber('12');
  Township? _township;

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final l10n = MmNrcLocalizations.of(context);
    final interactive = s.enabled && !s.readOnly;
    final townships = _state == null
        ? const <Township>[]
        : MmNrcData.townshipsOf(_state!);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        SizedBox(
          width: 180,
          child: MmNrcDropdown<StateDivision>(
            items: MmNrcData.states,
            value: _state,
            itemLabel: (st) => '${l10n.stateNumber(st)} ${l10n.stateName(st)}',
            enabled: s.enabled,
            readOnly: s.readOnly,
            decoration: MmNrcDecoration(labelText: l10n.stateLabel),
            onChanged: interactive
                ? (st) => setState(() {
                    _state = st;
                    _township = null;
                  })
                : null,
          ),
        ),
        SizedBox(
          width: 280,
          child: MmNrcDropdown<Township>(
            items: townships,
            value: _township,
            itemLabel: l10n.townshipShort,
            itemSearchText: (t) =>
                '${t.short.en} ${t.short.mm} ${t.name.en} ${t.name.mm}',
            itemBuilder: (context, t, _) =>
                Text('${l10n.townshipShort(t)}  ${l10n.townshipName(t)}'),
            enabled: s.enabled,
            readOnly: s.readOnly,
            errorText: s.showErrors && _township == null
                ? l10n.validationMessage(MmNrcValidationError.unknownTownship)
                : null,
            decoration: MmNrcDecoration(labelText: l10n.townshipLabel),
            onChanged: interactive
                ? (t) => setState(() => _township = t)
                : null,
          ),
        ),
      ],
    );
  }
}

class _TypeDemo extends StatefulWidget {
  const _TypeDemo({required this.settings});
  final ShowcaseSettings settings;

  @override
  State<_TypeDemo> createState() => _TypeDemoState();
}

class _TypeDemoState extends State<_TypeDemo> {
  Types? _type;

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final l10n = MmNrcLocalizations.of(context);
    return SizedBox(
      width: 220,
      child: MmNrcDropdown<Types>(
        items: MmNrcData.types,
        value: _type,
        showSearch: false,
        itemLabel: l10n.typeName,
        itemBuilder: (context, t, _) => Text('${t.name.en}  ${t.name.mm}'),
        enabled: s.enabled,
        readOnly: s.readOnly,
        errorText: s.showErrors && _type == null
            ? l10n.validationMessage(MmNrcValidationError.unknownType)
            : null,
        decoration: MmNrcDecoration(labelText: l10n.typeLabel),
        onChanged: s.enabled && !s.readOnly
            ? (t) => setState(() => _type = t)
            : null,
      ),
    );
  }
}

class _PickerDemo extends StatefulWidget {
  const _PickerDemo({required this.settings});
  final ShowcaseSettings settings;

  @override
  State<_PickerDemo> createState() => _PickerDemoState();
}

class _PickerDemoState extends State<_PickerDemo> {
  MmNrcValue? _result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilledButton.icon(
          icon: const Icon(Icons.badge_outlined),
          label: const Text('Open NRC picker'),
          onPressed: widget.settings.enabled
              ? () async {
                  final result = await MmNrcPicker.show(
                    context: context,
                    initialValue: _result,
                  );
                  if (result != null) setState(() => _result = result);
                }
              : null,
        ),
        const SizedBox(height: 16),
        if (_result == null)
          const Text('No NRC selected yet.')
        else
          MmNrcCard(value: _result!),
      ],
    );
  }
}

class _DisplayDemo extends StatelessWidget {
  const _DisplayDemo({required this.settings});
  final ShowcaseSettings settings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Compact'),
        const SizedBox(height: 4),
        MmNrcDisplay(value: sampleNrc, copyable: true),
        const SizedBox(height: 20),
        const Text('Expanded'),
        const SizedBox(height: 4),
        MmNrcDisplay(
          value: sampleNrc,
          layout: MmNrcDisplayLayout.expanded,
          copyable: true,
        ),
        const SizedBox(height: 20),
        const Text('Other script'),
        const SizedBox(height: 4),
        MmNrcDisplay(
          value: sampleNrc,
          locale: settings.locale == MmNrcLocale.english
              ? MmNrcLocale.myanmar
              : MmNrcLocale.english,
        ),
      ],
    );
  }
}

class _CardDemo extends StatefulWidget {
  const _CardDemo({required this.settings});
  final ShowcaseSettings settings;

  @override
  State<_CardDemo> createState() => _CardDemoState();
}

class _CardDemoState extends State<_CardDemo> {
  MmNrcCardLayout? _layout;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<MmNrcCardLayout?>(
          segments: const [
            ButtonSegment(value: null, label: Text('Responsive')),
            ButtonSegment(value: MmNrcCardLayout.list, label: Text('List')),
            ButtonSegment(value: MmNrcCardLayout.grid, label: Text('Grid')),
          ],
          selected: {_layout},
          onSelectionChanged: (v) => setState(() => _layout = v.first),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: MmNrcCard(value: sampleNrc, layout: _layout),
        ),
      ],
    );
  }
}
