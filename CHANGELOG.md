## Unreleased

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

### Changed

* Data is compiled into the package instead of loaded with `rootBundle`.
  The `MmNrc` methods keep their signatures and behavior but no longer need
  a Flutter binding. The JSON files remain in `assets/jsons/`.
* Raised the minimum Flutter version to 3.16.0.

### Deprecated

* `MmNrc.getNrcTownshipsByStateCode` and `MmNrc.getNrcTownshipsByStateId`
  return only the first township. Use `MmNrcData.townshipsByStateCode` or
  `MmNrcData.townshipsOf`.

## 0.0.1 - 23-Nov-2023

* Initial experimentation
