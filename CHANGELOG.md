## 0.1.0

Adaptive widgets, a Flutter-free core API and a cleaned-up dataset. See
the README ("Upgrading from 0.0.x") for migration notes on the breaking changes below.

### Breaking

* Every `id` in the state, township and type datasets is now a UUID v4.
  Township `stateId` values point to the new state ids. Apps that stored
  old ids must map them again.
* Removed 11 duplicate townships and corrected 4 township entries
  (short codes and state) in `township.json`.
* Removed the separate Naypyitaw state (number `9*`) and its 8 townships.
  Naypyitaw townships use NRC state code `9` and were already listed under
  Mandalay, so the dataset now has 14 states and 452 townships.
  `StateCode.NAYPYITAW` is kept but deprecated.

### Added

* `MmNrcData`: synchronous, unmodifiable lookups for states, townships and
  types (`stateByNumber`, `townshipsOf`, `townshipsByStateCode`,
  `findTownships`, `typeByName`, ...).
* `MmNrcValue`: structured NRC with resolved state, township and type.
* `MmNrcParser`: parses English and Myanmar NRCs, including loosely typed
  input (lowercase, spaces, Myanmar digits, `၀` for `ဝ`, full-width
  brackets). Reports an `MmNrcValidationError` on failure.
* `MmNrcValidator` and `MmNrcFormatter` (including English ⇄ Myanmar
  conversion) and `MmNrcNormalizer`.
* `MmNrcLocale` enum.
* `Name` is now exported.
* All models have `const` constructors.
* New UI entry point `package:mm_nrc/mm_nrc_ui.dart` (re-exports the core
  library). `package:mm_nrc/mm_nrc.dart` stays free of Flutter imports.
* Adaptive theming: `MmNrcPlatform` (auto / material / cupertino),
  `MmNrcThemeData` (also usable as a `ThemeData` extension), `MmNrcTheme`
  with `MmNrcTheme.merge`, and `MmNrcStyle`, which resolves widget,
  `MmNrcTheme`, extension and app-theme values in that order.
* Adaptive widgets (Material 3 or Cupertino):
  * `MmNrcFormField`: complete NRC entry with `Form` validate/save/reset,
    `MmNrcController`, required/optional, read-only and disabled states,
    custom item builders and a responsive one- or two-row layout.
  * `MmNrcInput`: registration number input with digit filtering, Myanmar
    digit display, clear button and validation.
  * `MmNrcDropdown`: searchable selector (`DropdownMenu` on Material, a
    modal list on Cupertino) with empty and loading states.
  * `MmNrcPicker.show`: returns an `MmNrcValue`; bottom sheet or Cupertino
    modal on phones, dialog on wide screens.
  * `MmNrcDisplay` (compact/expanded, copy) and `MmNrcCard` (list/grid).
* `MmNrcLabelPlacement` (`MmNrcThemeData.labelPlacement`): Material
  labels float inside fields, or sit above them. The default `auto` puts
  Myanmar labels above so they are not cut off.
* `MmNrcLocalizations` with English and Myanmar built in; custom labels by
  subclassing, other languages through a `LocalizationsDelegate`.
* README rewritten with screenshots; every public API is documented
  (`public_member_api_docs` is enforced).
* The example app is now an adaptive widget showcase: live previews of
  every widget, Material/Cupertino side by side, light/dark, English/
  Myanmar, color, radius, density and state controls, and copyable code.

### Changed

* Data is compiled into the package instead of loaded with `rootBundle`.
  The `MmNrc` methods keep their signatures and behavior but no longer need
  a Flutter binding. The JSON files remain in `assets/jsons/`.
* Requires Flutter 3.32.0 / Dart 3.8 or later (was Flutter 1.17 / Dart 3.2,
  which the package could not actually build with). CI tests the minimum.

### Deprecated

* `MmNrc.getNrcTownshipsByStateCode` and `MmNrc.getNrcTownshipsByStateId`
  return only the first township. Use `MmNrcData.townshipsByStateCode` or
  `MmNrcData.townshipsOf`.
* `StateCode.NAYPYITAW`: Naypyitaw townships use code 9 under Mandalay.

## 0.0.3 - 2024-01-30

* Updated the `StateCode` enum.

## 0.0.2 - 2023-12-04

* Formatting and documentation updates.

## 0.0.1 - 2023-11-23

* Initial experimentation
