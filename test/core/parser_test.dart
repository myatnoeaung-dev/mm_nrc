import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc.dart';

void main() {
  group('MmNrcParser.tryParse', () {
    test('parses English format', () {
      final nrc = MmNrcParser.tryParse('12/LAMANA(N)123456')!;
      expect(nrc.state.code, 'YANGON');
      expect(nrc.township.name.en, 'HLAING');
      expect(nrc.type.name.en, 'N');
      expect(nrc.number, '123456');
      expect(nrc.stateCode, '12');
    });

    test('parses Myanmar format to the same value', () {
      expect(
        MmNrcParser.tryParse('၁၂/လမန(နိုင်)၁၂၃၄၅၆'),
        MmNrcParser.tryParse('12/LAMANA(N)123456'),
      );
    });

    test('accepts loosely typed input', () {
      final expected = MmNrcParser.tryParse('12/LAMANA(N)123456');
      for (final input in [
        ' 12 / lamana ( n ) 123456 ',
        '12/LAMANA(N)၁၂၃၄၅၆',
        '၁၂/LAMANA(နိုင်)123456',
        '12／LAMANA（N）123456',
        '12/LAMANA(N)123​456',
      ]) {
        expect(MmNrcParser.tryParse(input), expected, reason: input);
      }
    });

    test('accepts ၀ (digit zero) and ဝ (letter wa) in township codes', () {
      final withWa = MmNrcParser.tryParse('၁/ဝမန(နိုင်)၁၂၃၄၅၆');
      final withZero = MmNrcParser.tryParse('၁/၀မန(နိုင်)၁၂၃၄၅၆');
      expect(withWa?.township.name.en, 'WAING MAW');
      expect(withZero, withWa);
    });

    test('resolves Naypyitaw townships under Mandalay (state code 9)', () {
      final nrc = MmNrcParser.tryParse('9/PAMANA(N)123456')!;
      expect(nrc.state.code, 'MANDALAY');
      expect(nrc.township.name.en, 'PYIN MA NA');
      expect(nrc.stateCode, '9');
      expect(nrc.format(), '9/PAMANA(N)123456');
    });
  });

  group('MmNrcParser.parseResult errors', () {
    final cases = <String?, MmNrcValidationError>{
      null: MmNrcValidationError.empty,
      '': MmNrcValidationError.empty,
      '   ': MmNrcValidationError.empty,
      '12LAMANAN123456': MmNrcValidationError.invalidFormat,
      '12/LAMANA/N/123456': MmNrcValidationError.invalidFormat,
      '123/LAMANA(N)123456': MmNrcValidationError.invalidFormat,
      '15/PAMANA(N)123456': MmNrcValidationError.unknownState,
      '16/LAMANA(N)123456': MmNrcValidationError.unknownState,
      '0/LAMANA(N)123456': MmNrcValidationError.unknownState,
      '12/XYZ(N)123456': MmNrcValidationError.unknownTownship,
      '1/LAMANA(N)123456': MmNrcValidationError.unknownTownship,
      '12/LAMANA(X)123456': MmNrcValidationError.unknownType,
      '12/LAMANA(N)12345': MmNrcValidationError.invalidNumber,
      '12/LAMANA(N)1234567': MmNrcValidationError.invalidNumber,
      '12/LAMANA(N)12345A': MmNrcValidationError.invalidNumber,
    };
    cases.forEach((input, error) {
      test('${input == null ? 'null' : "'$input'"} -> ${error.name}', () {
        final result = MmNrcParser.parseResult(input);
        expect(result.error, error);
        expect(result.value, isNull);
        expect(result.isValid, isFalse);
      });
    });
  });

  test('MmNrcParser.parse throws FormatException naming the error', () {
    expect(
      () => MmNrcParser.parse('12/LAMANA(N)12'),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('invalidNumber'),
        ),
      ),
    );
  });

  test('MmNrcValue.parse and tryParse delegate to the parser', () {
    expect(MmNrcValue.parse('12/LAMANA(N)123456').number, '123456');
    expect(MmNrcValue.tryParse('bad'), isNull);
  });
}
