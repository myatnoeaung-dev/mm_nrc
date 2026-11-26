import 'data/mm_nrc_data.dart';
import 'mm_nrc_normalizer.dart';
import 'mm_nrc_value.dart';

/// Why an NRC string failed to parse.
///
/// Errors are reported in this order: [empty], [invalidFormat],
/// [unknownState], [unknownTownship], [unknownType], [invalidNumber].
enum MmNrcValidationError {
  /// The input was `null` or blank.
  empty,

  /// The input is not shaped like `state/township(type)number`.
  invalidFormat,

  /// The state code is not 1 to 14.
  unknownState,

  /// The township short code does not exist in that state.
  unknownTownship,

  /// The type is not one of N, E, P, T, Y, S (or their Myanmar names).
  unknownType,

  /// The number is not exactly [MmNrcParser.numberLength] digits.
  invalidNumber,
}

/// The outcome of [MmNrcParser.parseResult]: either a [value] or an
/// [error], never both.
class MmNrcParseResult {
  const MmNrcParseResult._(this.value, this.error);

  /// The parsed NRC, or `null` if parsing failed.
  final MmNrcValue? value;

  /// The reason parsing failed, or `null` on success.
  final MmNrcValidationError? error;

  /// Whether parsing succeeded.
  bool get isValid => value != null;
}

/// Parses NRC strings written in English or Myanmar script.
///
/// Accepts `12/LAMANA(N)123456`, `၁၂/လမန(နိုင်)၁၂၃၄၅၆` and mixed or
/// loosely typed variants: lowercase letters, spaces, Myanmar or ASCII
/// digits, `၀` typed for `ဝ`, and full-width slash or brackets.
abstract final class MmNrcParser {
  /// Number of digits in an NRC registration number.
  static const numberLength = 6;

  static final _shape = RegExp(r'^([0-9၀-၉]{1,2})/([^()/]+)\(([^()/]+)\)(.+)$');
  static final _digits = RegExp(r'^[0-9]+$');

  /// Parses [input] and reports either the value or the first error.
  static MmNrcParseResult parseResult(String? input) {
    if (input == null || MmNrcNormalizer.clean(input).isEmpty) {
      return const MmNrcParseResult._(null, MmNrcValidationError.empty);
    }
    final match = _shape.firstMatch(MmNrcNormalizer.clean(input));
    if (match == null) {
      return const MmNrcParseResult._(null, MmNrcValidationError.invalidFormat);
    }
    final stateCode = MmNrcNormalizer.toEnglishDigits(match[1]!);
    if (MmNrcData.townshipsByStateCode(stateCode).isEmpty) {
      return const MmNrcParseResult._(null, MmNrcValidationError.unknownState);
    }
    final townships = MmNrcData.findTownships(
      stateCode: stateCode,
      short: match[2]!,
    );
    if (townships.isEmpty) {
      return const MmNrcParseResult._(
        null,
        MmNrcValidationError.unknownTownship,
      );
    }
    final type = MmNrcData.typeByName(match[3]!);
    if (type == null) {
      return const MmNrcParseResult._(null, MmNrcValidationError.unknownType);
    }
    final number = MmNrcNormalizer.toEnglishDigits(match[4]!);
    if (number.length != numberLength || !_digits.hasMatch(number)) {
      return const MmNrcParseResult._(null, MmNrcValidationError.invalidNumber);
    }
    final township = townships.first;
    final state = MmNrcData.stateOf(township);
    if (state == null) {
      // Only reachable if the bundled dataset is inconsistent.
      return const MmNrcParseResult._(null, MmNrcValidationError.unknownState);
    }
    return MmNrcParseResult._(
      MmNrcValue(
        state: state,
        township: township,
        type: type,
        number: number,
      ),
      null,
    );
  }

  /// Parses [input], returning `null` if it is not a valid NRC.
  ///
  /// When a township short code is shared by several townships, the first
  /// in dataset order is used; [MmNrcData.findTownships] returns all of
  /// them.
  static MmNrcValue? tryParse(String? input) => parseResult(input).value;

  /// Parses [input], throwing a [FormatException] if it is not valid.
  static MmNrcValue parse(String input) {
    final result = parseResult(input);
    final value = result.value;
    if (value == null) {
      throw FormatException('Invalid NRC (${result.error!.name})', input);
    }
    return value;
  }
}
