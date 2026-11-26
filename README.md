# mm_nrc

<p align="center">
  <img src="https://raw.githubusercontent.com/myatnoeaung-dev/mm_nrc/refs/heads/main/assets/mm_nrc_logo.png" width="150" alt="mm_nrc logo">
</p>

[![pub package](https://img.shields.io/pub/v/mm_nrc.svg)](https://pub.dev/packages/mm_nrc)
[![CI](https://github.com/myatnoeaung-dev/mm_nrc/actions/workflows/ci.yml/badge.svg)](https://github.com/myatnoeaung-dev/mm_nrc/actions/workflows/ci.yml)

Myanmar National Registration Card (NRC) data and utilities for Dart and
Flutter, plus ready-made input widgets that adapt to Material 3 or Cupertino
and inherit your app's theme.

```dart
MmNrcFormField(
  onChanged: (MmNrcValue? nrc) => debugPrint(nrc?.format()),
)
```

<p>
  <img src="https://raw.githubusercontent.com/myatnoeaung-dev/mm_nrc/refs/heads/main/doc/screenshots/showcase_desktop.png" width="100%" alt="Widget showcase on desktop">
</p>

## Features

**Core utilities** (`package:mm_nrc/mm_nrc.dart`, no Flutter imports)

- All 14 states and regions, 452 townships and 6 NRC types, compiled into
  the package: synchronous lookups, no asset loading.
- Parse NRCs written in English (`12/LAMANA(N)123456`) or Myanmar
  (`၁၂/လမန(နိုင်)၁၂၃၄၅၆`), tolerating lowercase, spaces, Myanmar digits,
  `၀` typed for `ဝ`, and full-width brackets.
- Validation with typed errors you can translate.
- Formatting and conversion between English and Myanmar script.

**Adaptive widgets** (`package:mm_nrc/mm_nrc_ui.dart`)

| Widget | Purpose |
|---|---|
| `MmNrcFormField` | Complete NRC entry: state, township, type and number, with `Form` integration |
| `MmNrcInput` | Registration number input |
| `MmNrcDropdown<T>` | Searchable selector for states, townships or types |
| `MmNrcPicker` | Modal NRC picker returning an `MmNrcValue` |
| `MmNrcDisplay` | Formatted NRC text with optional copy button |
| `MmNrcCard` | Card showing every part of an NRC |

- Material 3 or Cupertino, chosen per platform or forced.
- Inherits `ColorScheme`, `TextTheme`, `InputDecorationTheme` and
  `CupertinoTheme`; light and dark mode.
- English and Myanmar labels, names and digits; extensible to other
  languages.
- Keyboard, mouse and focus support for web and desktop.
- No dependencies beyond the Flutter SDK.

## Installation

```sh
flutter pub add mm_nrc
```

Requires Flutter 3.32 or later (Dart 3.8).

## Core utilities

```dart
import 'package:mm_nrc/mm_nrc.dart';

// Parse either script. Returns null when invalid.
final nrc = MmNrcValue.tryParse('၁၂/လမန(နိုင်)၁၂၃၄၅၆')!;
nrc.state.name.en;       // YANGON
nrc.township.name.mm;    // လှိုင်
nrc.type.name.en;        // N
nrc.number;              // 123456

// Format.
nrc.format();                              // 12/LAMANA(N)123456
nrc.format(locale: MmNrcLocale.myanmar);   // ၁၂/လမန(နိုင်)၁၂၃၄၅၆
MmNrcFormatter.convert('12/LAMANA(N)123456', to: MmNrcLocale.myanmar);

// Validate with a reason.
MmNrcValidator.validate('12/LAMANA(N)12345');
// MmNrcValidationError.invalidNumber
MmNrcValidator.isValid('12/LAMANA(N)123456'); // true

// Look up data synchronously.
MmNrcData.states;                          // 14 states and regions
MmNrcData.townshipsByStateCode('12');      // Yangon townships
MmNrcData.findTownships(stateCode: '12', short: 'lamana');
MmNrcData.typeByName('နိုင်');              // N
```

Naypyitaw townships use state code `9` on NRC cards and are listed under
Mandalay.

### Original API

The `MmNrc` methods from earlier versions still work unchanged, for example:

```dart
final nrc = MmNrc.splitNrc('12/LAMANA(N)123456');
final states = await MmNrc.states();
final township = await MmNrc.getNrcTownshipsByShortCode(shortCode: 'LAMANA');
final type = await MmNrc.getNrcTypeByName(nrcType: 'N');
```

## Widgets

```dart
import 'package:mm_nrc/mm_nrc_ui.dart'; // also exports the core library
```

### MmNrcFormField

```dart
final formKey = GlobalKey<FormState>();

Form(
  key: formKey,
  child: MmNrcFormField(
    decoration: const MmNrcDecoration(
      labelText: 'NRC Number',
      hintText: 'Enter NRC number',
      borderRadius: 12,
      filled: true,
    ),
    onChanged: (MmNrcValue? value) {}, // null until every part is valid
  ),
);

formKey.currentState!.validate();
```

- Built-in validation names the missing part ("Select a township"). Pass
  `isRequired: false` to allow an empty field, or `validator` to replace the
  rules.
- `initialValue`, `controller` (`MmNrcController`), `enabled`, `readOnly`,
  `showSearch`, `locale`, per-part decorations and item builders.
- One row on wide screens, two rows on phones.

```dart
final controller = MmNrcController();
MmNrcFormField(controller: controller);

controller.text = '12/LAMANA(N)123456'; // fill from a string
controller.nrc;                         // MmNrcValue? when complete
controller.value;                       // MmNrcSelection, partial input
```

### MmNrcPicker

```dart
final MmNrcValue? result = await MmNrcPicker.show(context: context);
```

| Platform | Presentation |
|---|---|
| Android, narrow web | Material bottom sheet |
| iOS | Cupertino modal popup |
| Windows, Linux, macOS, wide web, tablets | Centered dialog |

### MmNrcInput

```dart
MmNrcInput(
  validateNumber: true,
  onChanged: (String digits) {}, // always ASCII, shown in the active script
)
```

### MmNrcDropdown

```dart
MmNrcDropdown<Township>(
  items: MmNrcData.townshipsByStateCode('12'),
  value: township,
  itemLabel: (t) => t.short.en,
  itemSearchText: (t) => '${t.short.en} ${t.name.en} ${t.name.mm}',
  onChanged: (t) => setState(() => township = t),
)
```

Material renders a `DropdownMenu` (type to filter, arrow keys, Enter,
Escape). Cupertino opens a searchable list. Search ignores case and the
`၀`/`ဝ` difference. Supports `itemBuilder`, `emptyText`, `isLoading` and
`readOnly`.

### MmNrcDisplay and MmNrcCard

```dart
MmNrcDisplay(
  value: nrc,
  layout: MmNrcDisplayLayout.expanded, // adds township and state names
  copyable: true,
)

MmNrcCard(
  value: nrc,
  layout: null, // grid when wide, list when narrow
  rowBuilder: (context, label, value, style) => Text('$label: $value'),
)
```

## Platform adaptation

```dart
enum MmNrcPlatform { auto, material, cupertino }
```

`auto` (the default) renders Cupertino on iOS and macOS and Material 3
elsewhere. It reads `Theme.of(context).platform`, so `ThemeData.platform`
and `debugDefaultTargetPlatformOverride` work in apps and tests. Force a
design language for a subtree:

```dart
MmNrcTheme(
  platform: MmNrcPlatform.cupertino,
  child: MyApp(),
)
```

Design language and layout are independent: on macOS the widgets use
Cupertino styling but open dialogs, not phone-style bottom sheets.

<p>
  <img src="https://raw.githubusercontent.com/myatnoeaung-dev/mm_nrc/refs/heads/main/doc/screenshots/compare_dark.png" width="100%" alt="Material and Cupertino side by side in dark mode">
</p>

## Theme customization

The widgets inherit your app theme with no setup:

```dart
MaterialApp(
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
  ),
  home: Scaffold(body: MmNrcFormField(onChanged: (value) {})),
)
```

Customize at three levels. Each value comes from the first level that sets
it:

1. **One widget**: `theme:` and `decoration:` parameters.
2. **A subtree**: `MmNrcTheme` (use `MmNrcTheme.merge` to change only some
   fields).
3. **The whole app**: an `MmNrcThemeData` theme extension, which also
   animates with theme changes.

```dart
// App-wide
ThemeData(extensions: const [MmNrcThemeData(borderRadius: 12)]);

// Subtree
MmNrcTheme(
  data: const MmNrcThemeData(
    borderRadius: 12,
    spacing: 12,
    primaryColor: Colors.blue,
    filled: true,
    density: VisualDensity.compact,
    textStyle: TextStyle(fontWeight: FontWeight.w500), // merged, not replaced
  ),
  child: child,
);

// One widget
MmNrcFormField(theme: const MmNrcThemeData(primaryColor: Colors.red));
```

### Label placement

Material fields float their labels inside the outline by default. Myanmar
labels are taller and longer, so with `MmNrcLabelPlacement.auto` (the
default) they go above the field instead, as on Cupertino. Choose
explicitly with `labelPlacement`:

```dart
MmNrcTheme(
  data: const MmNrcThemeData(labelPlacement: MmNrcLabelPlacement.above),
  child: child,
)
```

`MmNrcThemeData` never changes the app's own `Theme`. Custom builders
receive an `MmNrcStyle` with the resolved colors, shapes and text styles.

## Localization

```dart
enum MmNrcLocale { myanmar, english }
```

The language follows, in order: a widget's `locale`, `MmNrcTheme`'s
`locale`, a `LocalizationsDelegate<MmNrcLocalizations>` registered by your
app, and finally the app locale (`my` gives Myanmar, anything else English).

<p>
  <img src="https://raw.githubusercontent.com/myatnoeaung-dev/mm_nrc/refs/heads/main/doc/screenshots/picker_myanmar.png" width="32%" alt="NRC picker in Myanmar">
  <img src="https://raw.githubusercontent.com/myatnoeaung-dev/mm_nrc/refs/heads/main/doc/screenshots/cupertino_phone.png" width="32%" alt="Cupertino NRC form field">
</p>

Change labels by subclassing a built-in localization:

```dart
class MyLabels extends MmNrcEnglishLocalizations {
  const MyLabels();
  @override
  String get stateLabel => 'Region';
}

MmNrcFormField(localizations: const MyLabels());
```

To add a language, subclass `MmNrcLocalizations` and register a
`LocalizationsDelegate<MmNrcLocalizations>` in your app.

## Upgrading from 0.0.x

The `MmNrc` API keeps its signatures, but the data changed:

- **Ids are UUIDs.** Every state, township and type `id` is new. If you
  stored ids, store the NRC string (`nrc.format()`) or the township `code`
  instead, and re-resolve with `MmNrcValue.tryParse` or `MmNrcData`.
- **14 states.** The separate Naypyitaw entry (`9*`) is gone; its townships
  are under Mandalay (`9`), as on NRC cards. `MmNrc.states()` returns 14
  items and `StateCode.NAYPYITAW` is deprecated.
- **Duplicates removed.** 11 duplicate townships were removed and 4
  corrected.
- **Deprecated:** `getNrcTownshipsByStateCode` and
  `getNrcTownshipsByStateId` return only the first township. Use
  `MmNrcData.townshipsByStateCode` or `MmNrcData.townshipsOf`.
- **No binding needed.** The data is compiled in, so the `MmNrc` methods no
  longer need `WidgetsFlutterBinding` or asset loading.

## Example

[`example/`](https://github.com/myatnoeaung-dev/mm_nrc/tree/main/example) is
a widget showcase: live previews of every widget, Material and Cupertino
side by side, light and dark, English and Myanmar, color, radius, density
and state controls, and copyable code.

```sh
cd example
flutter run -d chrome   # or windows, macos, linux, an emulator or a device
```

## Known limitations

- Material widgets need a `MaterialApp` (or `Material` ancestor). In a
  `CupertinoApp`, wrap the widgets in `MmNrcTheme(platform:
  MmNrcPlatform.cupertino)`.
- A few township short codes are shared by more than one township in the
  dataset (for example `7/KAKANA`). Parsing picks the first;
  `MmNrcData.findTownships` returns all of them.

## API documentation

See the [API reference on pub.dev](https://pub.dev/documentation/mm_nrc/latest/).

## Contributing

Issues and pull requests are welcome at
[github.com/myatnoeaung-dev/mm_nrc](https://github.com/myatnoeaung-dev/mm_nrc).

- The datasets live in `assets/jsons/`. After editing them, run
  `dart run tool/generate_data.dart`; the tests fail if the generated Dart
  data is out of date.
- Run `dart format .`, `flutter analyze` and `flutter test` before opening a
  pull request.
- Regenerate screenshots with
  `cd example && flutter test screenshots --update-goldens`.

## License

[MIT](LICENSE)
