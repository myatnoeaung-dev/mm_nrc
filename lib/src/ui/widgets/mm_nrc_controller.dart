import 'package:flutter/foundation.dart';

import '../../core/data/mm_nrc_data.dart';
import '../../core/mm_nrc_normalizer.dart';
import '../../core/mm_nrc_parser.dart';
import '../../core/mm_nrc_validator.dart';
import '../../core/mm_nrc_value.dart';
import '../../model/state.dart';
import '../../model/township.dart';
import '../../model/type.dart';

/// A possibly incomplete NRC being entered in an `MmNrcFormField`.
@immutable
class MmNrcSelection {
  /// Creates a selection. All parts are optional.
  const MmNrcSelection({
    this.state,
    this.township,
    this.type,
    this.number = '',
  });

  /// Creates a complete selection from [value], or an empty one.
  factory MmNrcSelection.fromValue(MmNrcValue? value) => value == null
      ? const MmNrcSelection()
      : MmNrcSelection(
          state: value.state,
          township: value.township,
          type: value.type,
          number: value.number,
        );

  /// An empty selection.
  static const empty = MmNrcSelection();

  /// The chosen state or region.
  final StateDivision? state;

  /// The chosen township; always in [state].
  final Township? township;

  /// The chosen NRC type.
  final Types? type;

  /// The entered registration number, as ASCII digits.
  final String number;

  /// Whether nothing has been entered.
  bool get isEmpty =>
      state == null && township == null && type == null && number.isEmpty;

  /// The first missing or invalid part, or `null` when complete.
  MmNrcValidationError? get error {
    if (isEmpty) return MmNrcValidationError.empty;
    if (state == null) return MmNrcValidationError.unknownState;
    if (township == null) return MmNrcValidationError.unknownTownship;
    if (type == null) return MmNrcValidationError.unknownType;
    return MmNrcValidator.validateNumber(number) == null
        ? null
        : MmNrcValidationError.invalidNumber;
  }

  /// The complete NRC, or `null` while any part is missing or invalid.
  MmNrcValue? get value => error == null
      ? MmNrcValue(
          state: state!,
          township: township!,
          type: type!,
          number: number,
        )
      : null;

  /// Returns a copy with [state] changed. Clears the township when it does
  /// not belong to the new state.
  MmNrcSelection withState(StateDivision? state) => MmNrcSelection(
    state: state,
    township: township != null && township!.stateId == state?.id
        ? township
        : null,
    type: type,
    number: number,
  );

  /// Returns a copy with [township] changed. Also sets the state to the
  /// township's state.
  MmNrcSelection withTownship(Township? township) => MmNrcSelection(
    state: township == null ? state : MmNrcData.stateOf(township) ?? state,
    township: township,
    type: type,
    number: number,
  );

  /// Returns a copy with [type] changed.
  MmNrcSelection withType(Types? type) => MmNrcSelection(
    state: state,
    township: township,
    type: type,
    number: number,
  );

  /// Returns a copy with [number] (either script) changed.
  MmNrcSelection withNumber(String number) => MmNrcSelection(
    state: state,
    township: township,
    type: type,
    number: MmNrcNormalizer.toEnglishDigits(MmNrcNormalizer.clean(number)),
  );

  @override
  bool operator ==(Object other) =>
      other is MmNrcSelection &&
      other.state == state &&
      other.township == township &&
      other.type == type &&
      other.number == number;

  @override
  int get hashCode => Object.hash(state, township, type, number);

  @override
  String toString() =>
      'MmNrcSelection(${state?.number.en}/${township?.short.en}'
      '(${type?.name.en})$number)';
}

/// Reads and drives an `MmNrcFormField`.
///
/// ```dart
/// final controller = MmNrcController();
/// // ...
/// MmNrcFormField(controller: controller);
/// // ...
/// controller.nrc; // MmNrcValue? once complete
/// controller.text = '12/LAMANA(N)123456';
/// ```
///
/// Dispose it when no longer needed.
class MmNrcController extends ValueNotifier<MmNrcSelection> {
  /// Creates a controller, optionally starting from [initialValue].
  MmNrcController([MmNrcValue? initialValue])
    : super(MmNrcSelection.fromValue(initialValue));

  /// The complete NRC, or `null` while incomplete.
  MmNrcValue? get nrc => value.value;

  /// Sets all parts from [nrc], or clears them when null.
  set nrc(MmNrcValue? nrc) => value = MmNrcSelection.fromValue(nrc);

  /// Parses [text] (English or Myanmar) and applies it. Invalid text clears
  /// the field.
  set text(String text) => nrc = MmNrcParser.tryParse(text);

  /// Clears every part.
  void clear() => value = MmNrcSelection.empty;
}
