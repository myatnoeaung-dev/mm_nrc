import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc.dart';

void main() {
  final nrc = MmNrcValue.parse('12/LAMANA(N)123456');

  group('MmNrcFormatter', () {
    test('formats English and Myanmar', () {
      expect(nrc.format(), '12/LAMANA(N)123456');
      expect(nrc.format(locale: MmNrcLocale.myanmar), '၁၂/လမန(နိုင်)၁၂၃၄၅၆');
      expect(
        MmNrcFormatter.format(nrc, locale: MmNrcLocale.myanmar),
        nrc.format(locale: MmNrcLocale.myanmar),
      );
    });

    test('formats Naypyitaw townships with state code 9', () {
      final npt = MmNrcValue.parse('9/PAMANA(N)123456');
      expect(npt.format(locale: MmNrcLocale.myanmar), '၉/ပမန(နိုင်)၁၂၃၄၅၆');
    });

    test('convert round-trips between scripts', () {
      const en = '12/LAMANA(N)123456';
      final mm = MmNrcFormatter.convert(en, to: MmNrcLocale.myanmar)!;
      expect(mm, '၁၂/လမန(နိုင်)၁၂၃၄၅၆');
      expect(MmNrcFormatter.convert(mm, to: MmNrcLocale.english), en);
      expect(MmNrcFormatter.convert('nope', to: MmNrcLocale.english), isNull);
    });

    test('toNrc produces the legacy model in either script', () {
      final en = nrc.toNrc();
      expect(
        [en.stateCode, en.townshipCode, en.nrcType, en.nrcNo],
        ['12', 'LAMANA', 'N', '123456'],
      );
      final mm = nrc.toNrc(locale: MmNrcLocale.myanmar);
      expect(
        [mm.stateCode, mm.townshipCode, mm.nrcType, mm.nrcNo],
        ['၁၂', 'လမန', 'နိုင်', '၁၂၃၄၅၆'],
      );
    });
  });

  group('MmNrcNormalizer', () {
    test('digit conversion', () {
      expect(MmNrcNormalizer.toEnglishDigits('၁၂၃၄၅၆၇၈၉၀'), '1234567890');
      expect(MmNrcNormalizer.toMyanmarDigits('1234567890'), '၁၂၃၄၅၆၇၈၉၀');
      expect(MmNrcNormalizer.toEnglishDigits('LAMANA'), 'LAMANA');
    });

    test('key unifies case, ၀/ဝ and dot-below/asat order', () {
      expect(MmNrcNormalizer.key('lamana'), MmNrcNormalizer.key('LAMANA'));
      expect(MmNrcNormalizer.key('၀မန'), MmNrcNormalizer.key('ဝမန'));
      // Same visible text, different order of asat (U+103A) and dot below (U+1037).
      expect(
        MmNrcNormalizer.key(
          String.fromCharCodes([0x1027, 0x100A, 0x103A, 0x1037]),
        ),
        MmNrcNormalizer.key(
          String.fromCharCodes([0x1027, 0x100A, 0x1037, 0x103A]),
        ),
      );
    });
  });

  group('MmNrcValidator', () {
    test('validate and isValid', () {
      expect(MmNrcValidator.validate('12/LAMANA(N)123456'), isNull);
      expect(MmNrcValidator.isValid('၁၂/လမန(နိုင်)၁၂၃၄၅၆'), isTrue);
      expect(
        MmNrcValidator.validate('12/LAMANA(N)1'),
        MmNrcValidationError.invalidNumber,
      );
      expect(MmNrcValidator.isValid(null), isFalse);
    });

    test('validateNumber', () {
      expect(MmNrcValidator.validateNumber('123456'), isNull);
      expect(MmNrcValidator.validateNumber('၁၂၃၄၅၆'), isNull);
      expect(MmNrcValidator.validateNumber(''), MmNrcValidationError.empty);
      expect(MmNrcValidator.validateNumber(null), MmNrcValidationError.empty);
      expect(
        MmNrcValidator.validateNumber('12345'),
        MmNrcValidationError.invalidNumber,
      );
      expect(
        MmNrcValidator.validateNumber('12a456'),
        MmNrcValidationError.invalidNumber,
      );
    });
  });

  group('MmNrcValue', () {
    test('equality, hashCode and copyWith', () {
      final same = MmNrcValue.parse('၁၂/လမန(နိုင်)၁၂၃၄၅၆');
      expect(same, nrc);
      expect(same.hashCode, nrc.hashCode);
      final changed = nrc.copyWith(number: '654321');
      expect(changed.number, '654321');
      expect(changed.township, nrc.township);
      expect(changed, isNot(nrc));
    });

    test('toString uses English format', () {
      expect(nrc.toString(), 'MmNrcValue(12/LAMANA(N)123456)');
    });
  });
}
