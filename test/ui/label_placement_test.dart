import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

import 'helpers.dart';

/// Whether the number input's label sits above its text field rather than
/// inside the InputDecoration.
bool numberLabelAbove(WidgetTester tester, String label) {
  final field = tester.widget<TextField>(numberField());
  if (field.decoration?.labelText != null) return false;
  final labelTop = tester.getBottomLeft(find.text(label)).dy;
  final fieldTop = tester.getTopLeft(numberField()).dy;
  return labelTop <= fieldTop;
}

void main() {
  testWidgets('auto: Myanmar labels go above Material fields', (tester) async {
    await pumpApp(tester, const MmNrcInput(locale: MmNrcLocale.myanmar));
    expect(numberLabelAbove(tester, 'နံပါတ်'), isTrue);
  });

  testWidgets('auto: English labels float inside Material fields', (
    tester,
  ) async {
    await pumpApp(tester, const MmNrcInput());
    final field = tester.widget<TextField>(numberField());
    expect(field.decoration?.labelText, 'Number');
  });

  testWidgets('explicit above and floating override auto', (tester) async {
    await pumpApp(
      tester,
      const MmNrcInput(
        theme: MmNrcThemeData(labelPlacement: MmNrcLabelPlacement.above),
      ),
    );
    expect(numberLabelAbove(tester, 'Number'), isTrue);

    await pumpApp(
      tester,
      const MmNrcInput(
        locale: MmNrcLocale.myanmar,
        theme: MmNrcThemeData(labelPlacement: MmNrcLabelPlacement.floating),
      ),
    );
    expect(
      tester.widget<TextField>(numberField()).decoration?.labelText,
      'နံပါတ်',
    );
  });

  testWidgets('Myanmar dropdown labels are shown in full above the menu', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MmNrcFormField(initialValue: sampleNrc, locale: MmNrcLocale.myanmar),
    );
    for (final label in [
      'ပြည်နယ်/တိုင်း',
      'မြို့နယ်',
      'အမျိုးအစား',
      'နံပါတ်',
    ]) {
      final text = find.text(label);
      expect(text, findsOneWidget, reason: label);
      expect(
        tester.widget<Text>(text).overflow,
        isNot(TextOverflow.ellipsis),
        reason: label,
      );
    }
    final menus = tester.widgetList<DropdownMenu<int>>(
      find.byType(DropdownMenu<int>),
    );
    expect(menus.every((m) => m.label == null), isTrue);
    // Labels line up: both rows start with a label above the fields.
    expect(
      tester.getTopLeft(find.text('ပြည်နယ်/တိုင်း')).dy,
      tester.getTopLeft(find.text('မြို့နယ်')).dy,
    );
  });

  testWidgets('MmNrcTheme sets placement for a subtree', (tester) async {
    await pumpApp(
      tester,
      const MmNrcTheme(
        data: MmNrcThemeData(labelPlacement: MmNrcLabelPlacement.above),
        child: MmNrcFormField(),
      ),
    );
    final menus = tester.widgetList<DropdownMenu<int>>(
      find.byType(DropdownMenu<int>),
    );
    expect(menus.every((m) => m.label == null), isTrue);
    expect(find.text('Township'), findsOneWidget);
  });

  testWidgets('Cupertino always reports labels above', (tester) async {
    late MmNrcStyle style;
    await pumpApp(
      tester,
      MmNrcTheme(
        platform: MmNrcPlatform.cupertino,
        data: const MmNrcThemeData(
          labelPlacement: MmNrcLabelPlacement.floating,
        ),
        child: Builder(
          builder: (context) {
            style = MmNrcStyle.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(style.labelsAbove, isTrue);
  });

  test('theme data copies, merges and compares labelPlacement', () {
    const a = MmNrcThemeData(labelPlacement: MmNrcLabelPlacement.above);
    expect(a.copyWith().labelPlacement, MmNrcLabelPlacement.above);
    expect(
      const MmNrcThemeData().merge(a).labelPlacement,
      MmNrcLabelPlacement.above,
    );
    expect(a, isNot(const MmNrcThemeData()));
    expect(
      a.lerp(const MmNrcThemeData(), 0.4).labelPlacement,
      a.labelPlacement,
    );
  });
}
