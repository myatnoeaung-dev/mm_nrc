import 'mm_nrc_normalizer.dart';
import 'mm_nrc_parser.dart';

/// Validates NRC strings and registration numbers.
///
/// Returns an [MmNrcValidationError] instead of a message so callers can
/// show text in any language.
abstract final class MmNrcValidator {
  /// The first problem with [input], or `null` if it is a valid NRC.
  static MmNrcValidationError? validate(String? input) =>
      MmNrcParser.parseResult(input).error;

  /// Whether [input] is a valid NRC in English or Myanmar script.
  static bool isValid(String? input) => validate(input) == null;

  /// Validates just the registration number part, for example `123456` or
  /// `၁၂၃၄၅၆`.
  ///
  /// Returns [MmNrcValidationError.empty] or
  /// [MmNrcValidationError.invalidNumber], or `null` if valid.
  static MmNrcValidationError? validateNumber(String? number) {
    final cleaned = number == null ? '' : MmNrcNormalizer.clean(number);
    if (cleaned.isEmpty) return MmNrcValidationError.empty;
    final digits = MmNrcNormalizer.toEnglishDigits(cleaned);
    final valid =
        digits.length == MmNrcParser.numberLength &&
        RegExp(r'^[0-9]+$').hasMatch(digits);
    return valid ? null : MmNrcValidationError.invalidNumber;
  }
}
