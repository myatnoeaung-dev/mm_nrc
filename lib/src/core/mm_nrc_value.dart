import '../model/nrc.dart';
import '../model/state.dart';
import '../model/township.dart';
import '../model/type.dart';
import 'mm_nrc_formatter.dart';
import 'mm_nrc_locale.dart';
import 'mm_nrc_parser.dart';

/// A complete, structured Myanmar NRC.
///
/// Holds the resolved [state], [township] and [type] objects plus the
/// [number] as ASCII digits. Create one with [MmNrcValue.parse],
/// [MmNrcValue.tryParse] or the constructor.
///
/// ```dart
/// final nrc = MmNrcValue.parse('၁၂/လမန(နိုင်)၁၂၃၄၅၆');
/// nrc.format(); // 12/LAMANA(N)123456
/// nrc.township.name.mm; // လှိုင်
/// ```
class MmNrcValue {
  /// Creates a value from already-resolved parts.
  ///
  /// [number] should contain ASCII digits only; use [MmNrcParser] to read
  /// user input.
  const MmNrcValue({
    required this.state,
    required this.township,
    required this.type,
    required this.number,
  });

  /// Parses [input] in English or Myanmar script.
  ///
  /// Throws a [FormatException] whose message describes the
  /// [MmNrcValidationError] if [input] is not a valid NRC.
  factory MmNrcValue.parse(String input) => MmNrcParser.parse(input);

  /// Parses [input], returning `null` if it is not a valid NRC.
  static MmNrcValue? tryParse(String input) => MmNrcParser.tryParse(input);

  /// The state or region the township belongs to.
  final StateDivision state;

  /// The township.
  final Township township;

  /// The NRC type (`N`, `E`, `P`, `T`, `Y` or `S`).
  final Types type;

  /// The registration number as ASCII digits, for example `123456`.
  final String number;

  /// The state code as printed on the card, in ASCII digits.
  String get stateCode => state.number.en;

  /// Formats the NRC in [locale], for example `12/LAMANA(N)123456` or
  /// `၁၂/လမန(နိုင်)၁၂၃၄၅၆`.
  String format({MmNrcLocale locale = MmNrcLocale.english}) =>
      MmNrcFormatter.format(this, locale: locale);

  /// Converts to the legacy string-based [Nrc] model in [locale].
  Nrc toNrc({MmNrcLocale locale = MmNrcLocale.english}) {
    final english = locale == MmNrcLocale.english;
    final digits = MmNrcFormatter.digits(locale);
    return Nrc(
      stateCode: digits(stateCode),
      townshipCode: english ? township.short.en : township.short.mm,
      nrcType: english ? type.name.en : type.name.mm,
      nrcNo: digits(number),
    );
  }

  /// Returns a copy with the given fields replaced.
  MmNrcValue copyWith({
    StateDivision? state,
    Township? township,
    Types? type,
    String? number,
  }) {
    return MmNrcValue(
      state: state ?? this.state,
      township: township ?? this.township,
      type: type ?? this.type,
      number: number ?? this.number,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MmNrcValue &&
        other.state == state &&
        other.township == township &&
        other.type == type &&
        other.number == number;
  }

  @override
  int get hashCode => Object.hash(state, township, type, number);

  @override
  String toString() => 'MmNrcValue(${format()})';
}
