import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

import 'helpers.dart';

void main() {
  group('MmNrcInput', () {
    testWidgets('renders Material TextField on Android', (tester) async {
      await pumpApp(tester, const MmNrcInput());
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(CupertinoTextField), findsNothing);
      expect(find.text('Number'), findsOneWidget);
    });

    testWidgets('renders CupertinoTextField on iOS', (tester) async {
      await pumpApp(tester, const MmNrcInput(), platform: TargetPlatform.iOS);
      expect(find.byType(CupertinoTextField), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('accepts only 6 digits and reports ASCII', (tester) async {
      final changes = <String>[];
      await pumpApp(tester, MmNrcInput(onChanged: changes.add));
      await tester.enterText(numberField(), '12a34567');
      expect(fieldText(tester), '123456');
      expect(changes.last, '123456');
    });

    testWidgets('shows Myanmar digits in Myanmar locale', (tester) async {
      final changes = <String>[];
      await pumpApp(
        tester,
        MmNrcInput(locale: MmNrcLocale.myanmar, onChanged: changes.add),
      );
      await tester.enterText(numberField(), '123456');
      expect(fieldText(tester), '၁၂၃၄၅၆');
      expect(changes.last, '123456');
      expect(find.text('နံပါတ်'), findsOneWidget);
    });

    testWidgets('clear button clears and reports empty', (tester) async {
      final changes = <String>[];
      await pumpApp(
        tester,
        MmNrcInput(initialValue: '123', onChanged: changes.add),
      );
      await tester.tap(find.byTooltip('Clear'));
      await tester.pump();
      expect(fieldText(tester), isEmpty);
      expect(changes, ['']);
      expect(find.byTooltip('Clear'), findsNothing);
    });

    testWidgets('no clear button when read-only or disabled', (tester) async {
      await pumpApp(
        tester,
        const Column(
          children: [
            MmNrcInput(initialValue: '1', readOnly: true),
            MmNrcInput(initialValue: '2', enabled: false),
          ],
        ),
      );
      expect(find.byTooltip('Clear'), findsNothing);
      final fields = tester.widgetList<TextField>(find.byType(TextField));
      expect(fields.first.readOnly, isTrue);
      expect(fields.last.enabled, isFalse);
    });

    testWidgets('validateNumber integrates with Form', (tester) async {
      final formKey = GlobalKey<FormState>();
      await pumpApp(
        tester,
        Form(key: formKey, child: const MmNrcInput(validateNumber: true)),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Please enter an NRC'), findsOneWidget);
      await tester.enterText(numberField(), '123');
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('NRC number must be 6 digits'), findsOneWidget);
      await tester.enterText(numberField(), '123456');
      expect(formKey.currentState!.validate(), isTrue);
    });

    testWidgets('does not dispose an external controller', (tester) async {
      final controller = TextEditingController(text: '1');
      addTearDown(controller.dispose);
      await pumpApp(tester, MmNrcInput(controller: controller));
      await tester.pumpWidget(const SizedBox());
      controller.text = '2'; // Throws if disposed.
      expect(controller.text, '2');
    });

    testWidgets('Tab moves focus into the input', (tester) async {
      await pumpApp(tester, const MmNrcInput());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.focusNode!.hasFocus, isTrue);
    });
  });

  group('MmNrcDropdown', () {
    Widget dropdown({
      ValueChanged<StateDivision?>? onChanged,
      StateDivision? value,
      List<StateDivision>? items,
      bool readOnly = false,
      FocusNode? focusNode,
    }) => MmNrcDropdown<StateDivision>(
      items: items ?? MmNrcData.states,
      value: value,
      itemLabel: (s) => s.number.en,
      itemSearchText: (s) => '${s.number.en} ${s.name.en}',
      itemBuilder: (context, s, _) => Text('${s.number.en} ${s.name.en}'),
      onChanged: onChanged ?? (_) {},
      readOnly: readOnly,
      focusNode: focusNode,
      decoration: const MmNrcDecoration(labelText: 'State'),
    );

    testWidgets('Material: selects from DropdownMenu', (tester) async {
      StateDivision? picked;
      await pumpApp(tester, dropdown(onChanged: (s) => picked = s));
      expect(find.byType(DropdownMenu<int>), findsOneWidget);
      await tester.tap(find.byType(DropdownMenu<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2 KAYAH').hitTestable());
      await tester.pumpAndSettle();
      expect(picked?.code, 'KAYAH');
    });

    testWidgets('Material: search filters and shows empty state', (
      tester,
    ) async {
      await pumpApp(tester, dropdown());
      await tester.tap(find.byType(DropdownMenu<int>));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'yang');
      await tester.pumpAndSettle();
      // DropdownMenu keeps an offstage copy of all items for sizing; only
      // hit-testable items are actually shown.
      expect(find.text('12 YANGON').hitTestable(), findsOneWidget);
      expect(find.text('1 KACHIN').hitTestable(), findsNothing);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No results').hitTestable(), findsOneWidget);
    });

    testWidgets('Cupertino: opens a list and selects', (tester) async {
      StateDivision? picked;
      await pumpApp(
        tester,
        dropdown(onChanged: (s) => picked = s),
        platform: TargetPlatform.iOS,
      );
      expect(find.byType(DropdownMenu<int>), findsNothing);
      await tester.tap(find.text('State'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoSearchTextField), findsOneWidget);
      await tester.enterText(find.byType(CupertinoSearchTextField), 'man');
      await tester.pumpAndSettle();
      expect(find.text('1 KACHIN'), findsNothing);
      await tester.tap(find.text('9 MANDALAY'));
      await tester.pumpAndSettle();
      expect(picked?.code, 'MANDALAY');
      expect(find.byType(CupertinoSearchTextField), findsNothing);
    });

    testWidgets('Cupertino: empty list shows empty text', (tester) async {
      await pumpApp(
        tester,
        dropdown(items: const []),
        platform: TargetPlatform.iOS,
      );
      await tester.tap(find.text('State'));
      await tester.pumpAndSettle();
      expect(find.text('No results'), findsOneWidget);
    });

    testWidgets('Cupertino: keyboard Enter opens, Tab and Enter select', (
      tester,
    ) async {
      StateDivision? picked;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpApp(
        tester,
        dropdown(onChanged: (s) => picked = s, focusNode: focus),
        platform: TargetPlatform.macOS,
        size: desktop,
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      // Desktop width: centered dialog with focused search field.
      expect(find.byType(CupertinoSearchTextField), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab); // first item
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(picked, isNotNull);
    });

    testWidgets('read-only shows the value without a menu', (tester) async {
      await pumpApp(
        tester,
        dropdown(value: MmNrcData.states[11], readOnly: true),
      );
      expect(find.byType(DropdownMenu<int>), findsNothing);
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('updates the shown label when value changes', (tester) async {
      Widget build(StateDivision? v) => dropdown(value: v);
      await pumpApp(tester, build(MmNrcData.states[0]));
      expect(find.text('1'), findsOneWidget);
      await pumpApp(tester, build(MmNrcData.states[11]));
      expect(find.text('12'), findsOneWidget);
      await pumpApp(tester, build(null));
      expect(find.text('12'), findsNothing);
    });
  });
}
