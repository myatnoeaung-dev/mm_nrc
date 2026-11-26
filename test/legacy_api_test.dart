// Guards the original MmNrc API against behavior changes.
// ignore_for_file: deprecated_member_use_from_same_package

import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc.dart';

void main() {
  test('works without a Flutter binding (no asset loading)', () async {
    // No TestWidgetsFlutterBinding.ensureInitialized(): the old rootBundle
    // implementation required one.
    expect(await MmNrc.states(), hasLength(14));
  });

  test('states, townships and types return fresh mutable lists', () async {
    final states = await MmNrc.states();
    final townships = await MmNrc.townships();
    final types = await MmNrc.types();
    expect(townships, hasLength(MmNrcData.townships.length));
    expect(types, hasLength(6));
    states.removeLast();
    townships.clear();
    expect(await MmNrc.states(), hasLength(14));
    expect(await MmNrc.townships(), isNotEmpty);
  });

  test('checkValid keeps its English-only regex behavior', () {
    expect(MmNrc.checkValid(enNrcString: '12/LAMANA(N)123456'), isTrue);
    // Regex only: unknown townships still pass, as before.
    expect(MmNrc.checkValid(enNrcString: '12/ad(N)222015'), isTrue);
    expect(MmNrc.checkValid(enNrcString: '၁၂/လမန(နိုင်)၁၂၃၄၅၆'), isFalse);
    expect(MmNrc.checkValid(enNrcString: '12/LAMANA(N)12345'), isFalse);
  });

  test('splitNrc splits without validating', () {
    final nrc = MmNrc.splitNrc('12/YABANA(နိုင်)222015');
    expect(
      [nrc.stateCode, nrc.townshipCode, nrc.nrcType, nrc.nrcNo],
      ['12', 'YABANA', 'နိုင်', '222015'],
    );
    expect(() => MmNrc.splitNrc('bad'), throwsRangeError);
  });

  test('getStateByStateCode', () async {
    final state = await MmNrc.getStateByStateCode(
      stateCode: StateCode.YANGON.code,
    );
    expect(state?.code, 'YANGON');
    expect((await MmNrc.getStateByStateCode(stateCode: '၁၂'))?.code, 'YANGON');
    expect(() => MmNrc.getStateByStateCode(stateCode: '99'), throwsStateError);
  });

  test(
    'township lookups return the first match and throw when missing',
    () async {
      final byShort = await MmNrc.getNrcTownshipsByShortCode(
        shortCode: 'LAMANA',
      );
      expect(byShort.short.en, 'LAMANA');
      final byState = await MmNrc.getNrcTownshipsByStateCode(stateCode: '12');
      expect(byState, MmNrcData.townshipsByStateCode('12').first);
      final yangon = MmNrcData.stateByNumber('12')!;
      final byStateId = await MmNrc.getNrcTownshipsByStateId(
        stateId: yangon.id,
      );
      expect(byStateId, MmNrcData.townshipsOf(yangon).first);
      expect(
        () => MmNrc.getNrcTownshipsByShortCode(shortCode: 'NOPE'),
        throwsStateError,
      );
    },
  );

  test('type lookups', () async {
    final n = await MmNrc.getNrcTypeByName(nrcType: 'N');
    expect(n.name.mm, 'နိုင်');
    expect((await MmNrc.getNrcTypeByName(nrcType: 'ဧည့်')).name.en, 'E');
    expect((await MmNrc.getNrcTypeById(typeId: n.id)), n);
    expect(() => MmNrc.getNrcTypeByName(nrcType: 'X'), throwsStateError);
  });

  test('models have const constructors', () {
    const name = Name(en: 'A', mm: 'က');
    const nrc = Nrc(
      stateCode: '1',
      townshipCode: 'A',
      nrcType: 'N',
      nrcNo: '1',
    );
    expect(name.en, 'A');
    expect(nrc.nrcNo, '1');
  });
}
