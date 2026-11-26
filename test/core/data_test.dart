import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc.dart';

List<dynamic> _json(String name) =>
    jsonDecode(File('assets/jsons/$name.json').readAsStringSync())
        as List<dynamic>;

final _uuidV4 = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

void main() {
  group('generated data matches JSON assets', () {
    // If these fail, run: dart run tool/generate_data.dart
    test('states', () {
      expect(MmNrcData.states.map((e) => e.toMap()).toList(), _json('state'));
    });
    test('townships', () {
      expect(
        MmNrcData.townships.map((e) => e.toMap()).toList(),
        _json('township'),
      );
    });
    test('types', () {
      expect(MmNrcData.types.map((e) => e.toMap()).toList(), _json('type'));
    });
  });

  group('data integrity', () {
    test('has 14 states and 6 types', () {
      expect(MmNrcData.states, hasLength(14));
      expect(
        MmNrcData.states.map((s) => s.number.en),
        List.generate(14, (i) => '${i + 1}'),
      );
      expect(MmNrcData.types.map((t) => t.name.en), [
        'N',
        'E',
        'P',
        'T',
        'Y',
        'S',
      ]);
    });

    test('every id is a unique UUID v4', () {
      final ids = [
        ...MmNrcData.states.map((e) => e.id),
        ...MmNrcData.townships.map((e) => e.id),
        ...MmNrcData.types.map((e) => e.id),
      ];
      expect(ids.where((id) => !_uuidV4.hasMatch(id)), isEmpty);
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('every township points to a state with the same number', () {
      for (final t in MmNrcData.townships) {
        final state = MmNrcData.stateOf(t);
        expect(state, isNotNull, reason: t.code);
        expect(state!.number.en, t.stateCode, reason: t.code);
      }
    });

    test('every state has townships', () {
      for (final s in MmNrcData.states) {
        expect(MmNrcData.townshipsOf(s), isNotEmpty, reason: s.code);
      }
    });

    test('lists are unmodifiable', () {
      expect(
        () => MmNrcData.states.add(MmNrcData.states.first),
        throwsUnsupportedError,
      );
      expect(
        () => MmNrcData.townshipsByStateCode('12').clear(),
        throwsUnsupportedError,
      );
    });
  });

  group('lookups', () {
    test('stateByNumber in both scripts', () {
      expect(MmNrcData.stateByNumber('12')?.code, 'YANGON');
      expect(MmNrcData.stateByNumber('၁၂')?.code, 'YANGON');
      expect(MmNrcData.stateByNumber('9')?.code, 'MANDALAY');
      expect(MmNrcData.stateByNumber('15'), isNull);
      expect(MmNrcData.stateByNumber('99'), isNull);
    });

    test('townshipsByStateCode accepts both scripts', () {
      final mandalay = MmNrcData.townshipsByStateCode('9');
      expect(mandalay.map((t) => t.stateCode).toSet(), {'9'});
      expect(MmNrcData.townshipsByStateCode('၉'), mandalay);
    });

    test('Naypyitaw townships are listed under Mandalay', () {
      final names = MmNrcData.townshipsByStateCode('9').map((t) => t.name.en);
      expect(names, containsAll(['PYIN MA NA', 'ZA BU THIRI', 'TATKON']));
      expect(
        MmNrcData.townships.where((t) => t.stateCode.contains('*')),
        isEmpty,
      );
    });

    test('findTownships matches English, Myanmar and ၀/ဝ variants', () {
      expect(
        MmNrcData.findTownships(
          stateCode: '12',
          short: 'lamana',
        ).single.name.en,
        'HLAING',
      );
      expect(
        MmNrcData.findTownships(stateCode: '12', short: 'လမန').single.name.en,
        'HLAING',
      );
      // Dataset stores ၀မန (digit zero); users usually type ဝမန (letter wa).
      expect(
        MmNrcData.findTownships(stateCode: '1', short: 'ဝမန').single.name.en,
        'WAING MAW',
      );
    });

    test('findTownships returns every township sharing a short code', () {
      expect(
        MmNrcData.findTownships(stateCode: '7', short: 'KAKANA'),
        hasLength(2),
      );
    });

    test('typeByName in both scripts and any case', () {
      expect(MmNrcData.typeByName('N')?.name.mm, 'နိုင်');
      expect(MmNrcData.typeByName('n')?.name.mm, 'နိုင်');
      expect(MmNrcData.typeByName('ဧည့်')?.name.en, 'E');
      expect(MmNrcData.typeByName('X'), isNull);
    });
  });
}
