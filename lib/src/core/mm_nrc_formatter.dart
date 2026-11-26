import 'mm_nrc_locale.dart';
import 'mm_nrc_normalizer.dart';
import 'mm_nrc_parser.dart';
import 'mm_nrc_value.dart';

/// Formats NRC values and converts NRC strings between scripts.
abstract final class MmNrcFormatter {
  /// Formats [value] in [locale].
  ///
  /// English: `12/LAMANA(N)123456`.
  /// Myanmar: `၁၂/လမန(နိုင်)၁၂၃၄၅၆`.
  static String format(
    MmNrcValue value, {
    MmNrcLocale locale = MmNrcLocale.english,
  }) {
    final nrc = value.toNrc(locale: locale);
    return '${nrc.stateCode}/${nrc.townshipCode}(${nrc.nrcType})${nrc.nrcNo}';
  }

  /// Parses [input] in either script and re-formats it in [to].
  ///
  /// Returns `null` if [input] is not a valid NRC.
  ///
  /// ```dart
  /// MmNrcFormatter.convert('12/LAMANA(N)123456', to: MmNrcLocale.myanmar);
  /// // ၁၂/လမန(နိုင်)၁၂၃၄၅၆
  /// ```
  static String? convert(String input, {required MmNrcLocale to}) =>
      MmNrcParser.tryParse(input)?.format(locale: to);

  /// The digit converter for [locale].
  static String Function(String) digits(MmNrcLocale locale) =>
      locale == MmNrcLocale.english
          ? MmNrcNormalizer.toEnglishDigits
          : MmNrcNormalizer.toMyanmarDigits;
}
