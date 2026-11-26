/// Text normalization helpers for NRC input and matching.
///
/// Users type NRCs in many slightly different ways: Myanmar or ASCII
/// digits, `၀` (digit zero) instead of `ဝ` (letter wa), stray spaces,
/// zero-width characters, full-width brackets, or lowercase letters. These
/// helpers reduce such variants to one canonical form.
abstract final class MmNrcNormalizer {
  static const _myanmarZero = 0x1040; // ၀
  static const _myanmarWa = 0x101D; // ဝ
  static const _asat = '်'; // ်
  static const _dotBelow = '့'; // ့

  static final _invisible = RegExp('[​‌‍﻿­]');
  static final _whitespace = RegExp(r'\s+');

  /// Converts Myanmar digits (`၀`-`၉`) in [input] to ASCII digits.
  static String toEnglishDigits(String input) {
    final out = StringBuffer();
    for (final rune in input.runes) {
      out.writeCharCode(
        rune >= 0x1040 && rune <= 0x1049 ? rune - 0x1040 + 0x30 : rune,
      );
    }
    return out.toString();
  }

  /// Converts ASCII digits (`0`-`9`) in [input] to Myanmar digits.
  static String toMyanmarDigits(String input) {
    final out = StringBuffer();
    for (final rune in input.runes) {
      out.writeCharCode(
        rune >= 0x30 && rune <= 0x39 ? rune - 0x30 + 0x1040 : rune,
      );
    }
    return out.toString();
  }

  /// Prepares raw user input for parsing.
  ///
  /// Removes whitespace and invisible characters, and maps full-width
  /// slash and brackets to their ASCII forms. Letters and digits are left
  /// as typed; [MmNrcNormalizer.key] handles those per component.
  static String clean(String input) => input
      .replaceAll(_invisible, '')
      .replaceAll(_whitespace, '')
      .replaceAll('／', '/')
      .replaceAll('（', '(')
      .replaceAll('）', ')');

  /// Canonical comparison key for township short codes and NRC type names.
  ///
  /// Latin text is upper-cased. In Myanmar text, `၀` (digit zero) becomes
  /// `ဝ` (letter wa), and the two possible orders of dot-below and asat are
  /// unified, so visually identical strings compare equal.
  static String key(String input) {
    final cleaned = clean(input).toUpperCase();
    final out = StringBuffer();
    for (final rune in cleaned.runes) {
      out.writeCharCode(rune == _myanmarZero ? _myanmarWa : rune);
    }
    return out.toString().replaceAll('$_asat$_dotBelow', '$_dotBelow$_asat');
  }
}
