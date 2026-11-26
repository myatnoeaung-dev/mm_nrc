import '../../model/state.dart';
import '../../model/township.dart';
import '../../model/type.dart';
import '../mm_nrc_normalizer.dart';
import 'mm_nrc_states.g.dart';
import 'mm_nrc_townships.g.dart';
import 'mm_nrc_types.g.dart';

/// Synchronous, in-memory access to the NRC states, townships and types.
///
/// The data is compiled into the package, so no asset loading or `await`
/// is needed. All returned lists are unmodifiable.
///
/// Naypyitaw townships use NRC state code `9` and are listed under
/// Mandalay Region; there is no separate Naypyitaw state.
abstract final class MmNrcData {
  /// All 14 states and regions, in NRC number order.
  static List<StateDivision> get states => kMmNrcStates;

  /// All townships, in dataset order.
  static List<Township> get townships => kMmNrcTownships;

  /// All NRC types (`N`, `E`, `P`, `T`, `Y`, `S`).
  static List<Types> get types => kMmNrcTypes;

  static final Map<String, StateDivision> _statesById = {
    for (final s in kMmNrcStates) s.id: s,
  };

  static final Map<String, Township> _townshipsById = {
    for (final t in kMmNrcTownships) t.id: t,
  };

  static final Map<String, List<Township>> _townshipsByStateId = () {
    final map = <String, List<Township>>{};
    for (final t in kMmNrcTownships) {
      (map[t.stateId] ??= []).add(t);
    }
    return {
      for (final e in map.entries) e.key: List<Township>.unmodifiable(e.value),
    };
  }();

  /// The state with the given [id], or `null`.
  static StateDivision? stateById(String id) => _statesById[id];

  /// The state with NRC number [number] in either script, for example `12`
  /// or `၁၂`. Returns `null` if none matches.
  static StateDivision? stateByNumber(String number) {
    final code = MmNrcNormalizer.toEnglishDigits(MmNrcNormalizer.clean(number));
    for (final s in kMmNrcStates) {
      if (s.number.en == code) return s;
    }
    return null;
  }

  /// The state a [township] belongs to, or `null` if its `stateId` is
  /// unknown.
  static StateDivision? stateOf(Township township) =>
      _statesById[township.stateId];

  /// The township with the given [id], or `null`.
  static Township? townshipById(String id) => _townshipsById[id];

  /// All townships in [state].
  static List<Township> townshipsOf(StateDivision state) =>
      _townshipsByStateId[state.id] ?? const [];

  /// All townships whose NRC state code is [stateCode].
  ///
  /// Accepts ASCII or Myanmar digits.
  static List<Township> townshipsByStateCode(String stateCode) {
    final code =
        MmNrcNormalizer.toEnglishDigits(MmNrcNormalizer.clean(stateCode));
    return List.unmodifiable(
      kMmNrcTownships.where((t) => t.stateCode == code),
    );
  }

  /// Townships matching an NRC state code and township short code.
  ///
  /// [short] may be English (`LAMANA`, any case) or Myanmar (`လမန`).
  /// Usually returns one township. A few short codes are shared by more
  /// than one township in the dataset; all matches are returned in
  /// dataset order.
  static List<Township> findTownships({
    required String stateCode,
    required String short,
  }) {
    final key = MmNrcNormalizer.key(short);
    return List.unmodifiable(
      townshipsByStateCode(stateCode).where(
        (t) =>
            MmNrcNormalizer.key(t.short.en) == key ||
            MmNrcNormalizer.key(t.short.mm) == key,
      ),
    );
  }

  /// The NRC type with the given [id], or `null`.
  static Types? typeById(String id) {
    for (final t in kMmNrcTypes) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// The NRC type named [name] in either script (`N`, `n`, `နိုင်`), or
  /// `null`.
  static Types? typeByName(String name) {
    final key = MmNrcNormalizer.key(name);
    for (final t in kMmNrcTypes) {
      if (MmNrcNormalizer.key(t.name.en) == key ||
          MmNrcNormalizer.key(t.name.mm) == key) {
        return t;
      }
    }
    return null;
  }
}
