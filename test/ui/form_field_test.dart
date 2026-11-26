import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

import 'helpers.dart';

void main() {
  final yangon = MmNrcData.stateByNumber('12')!;
  final kachin = MmNrcData.stateByNumber('1')!;

  testWidgets('basic usage renders four labeled parts', (tester) async {
    await pumpApp(tester, MmNrcFormField(onChanged: (_) {}));
    // DropdownMenu also renders its label in an offstage sizing copy.
    for (final label in ['State/Region', 'Township', 'Type', 'Number']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.byType(MmNrcDropdown<StateDivision>), findsOneWidget);
    expect(find.byType(MmNrcDropdown<Township>), findsOneWidget);
    expect(find.byType(MmNrcDropdown<Types>), findsOneWidget);
    expect(find.byType(MmNrcInput), findsOneWidget);
  });

  testWidgets('initial value fills every part', (tester) async {
    await pumpApp(tester, MmNrcFormField(initialValue: sampleNrc));
    expect(find.text('12'), findsOneWidget);
    expect(find.text('LAMANA'), findsOneWidget);
    expect(find.text('N'), findsOneWidget);
    expect(fieldText(tester), '123456');
  });

  testWidgets('Material: complete entry through the UI', (tester) async {
    final values = <MmNrcValue?>[];
    await pumpApp(tester, MmNrcFormField(onChanged: values.add));

    Future<void> pick(int dropdown, String item) async {
      await tester.tap(find.byType(DropdownMenu<int>).at(dropdown));
      await tester.pumpAndSettle();
      await tester.tap(find.text(item).hitTestable());
      await tester.pumpAndSettle();
    }

    await pick(0, '1  Kachin');
    await pick(1, 'HAPANA  Ho Pin');
    await pick(2, 'N  နိုင်');
    expect(values, isEmpty, reason: 'incomplete until the number is set');
    await tester.enterText(numberField(), '123456');
    await tester.pump();
    expect(values.single?.format(), '1/HAPANA(N)123456');
  });

  testWidgets('Cupertino: complete entry through the UI', (tester) async {
    final values = <MmNrcValue?>[];
    await pumpApp(
      tester,
      MmNrcFormField(onChanged: values.add),
      platform: TargetPlatform.iOS,
    );
    expect(find.byType(DropdownMenu<int>), findsNothing);

    Future<void> pick(String field, String search, String item) async {
      await tester.tap(find.text(field));
      await tester.pumpAndSettle();
      if (search.isNotEmpty) {
        await tester.enterText(find.byType(CupertinoSearchTextField), search);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(item));
      await tester.pumpAndSettle();
    }

    await pick('State/Region', 'yangon', '12  Yangon');
    await pick('Township', 'hlaing', 'LAMANA  Hlaing');
    await pick('Type', '', 'N  နိုင်');
    await tester.enterText(numberField(), '654321');
    await tester.pump();
    expect(values.single?.format(), '12/LAMANA(N)654321');
  });

  testWidgets('changing state clears a township from another state', (
    tester,
  ) async {
    final controller = MmNrcController(sampleNrc);
    addTearDown(controller.dispose);
    await pumpApp(tester, MmNrcFormField(controller: controller));
    controller.value = controller.value.withState(kachin);
    await tester.pump();
    expect(controller.value.township, isNull);
    expect(controller.value.type?.name.en, 'N');
    expect(find.text('LAMANA'), findsNothing);
  });

  testWidgets('township list is empty until a state is chosen', (tester) async {
    await pumpApp(tester, const MmNrcFormField(), platform: TargetPlatform.iOS);
    await tester.tap(find.text('Township'));
    await tester.pumpAndSettle();
    expect(find.text('Select a state/region first'), findsOneWidget);
  });

  group('validation', () {
    Future<GlobalKey<FormState>> pumpForm(
      WidgetTester tester,
      MmNrcFormField field,
    ) async {
      final key = GlobalKey<FormState>();
      await pumpApp(tester, Form(key: key, child: field));
      return key;
    }

    testWidgets('required field rejects empty input', (tester) async {
      final form = await pumpForm(tester, const MmNrcFormField());
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Please enter an NRC'), findsOneWidget);
    });

    testWidgets('optional field accepts empty input', (tester) async {
      final form = await pumpForm(
        tester,
        const MmNrcFormField(isRequired: false),
      );
      expect(form.currentState!.validate(), isTrue);
    });

    testWidgets('names the first missing part', (tester) async {
      final controller = MmNrcController();
      addTearDown(controller.dispose);
      final form = await pumpForm(
        tester,
        MmNrcFormField(controller: controller, isRequired: false),
      );
      controller.value = const MmNrcSelection().withState(yangon);
      await tester.pump();
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Select a township'), findsOneWidget);

      controller.nrc = sampleNrc;
      controller.value = controller.value.withNumber('12');
      await tester.pump();
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('NRC number must be 6 digits'), findsOneWidget);
    });

    testWidgets('custom validator replaces built-in rules', (tester) async {
      final form = await pumpForm(
        tester,
        MmNrcFormField(
          validator: (value) => value == null ? 'Please enter NRC' : null,
        ),
      );
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Please enter NRC'), findsOneWidget);
      expect(find.text('Please enter an NRC'), findsNothing);
    });

    testWidgets('save and reset', (tester) async {
      MmNrcValue? saved;
      final controller = MmNrcController(sampleNrc);
      addTearDown(controller.dispose);
      final form = await pumpForm(
        tester,
        MmNrcFormField(controller: controller, onSaved: (v) => saved = v),
      );
      form.currentState!.save();
      expect(saved, sampleNrc);
      controller.clear();
      await tester.pump();
      form.currentState!.reset();
      await tester.pump();
      expect(controller.nrc, sampleNrc);
      expect(find.text('LAMANA'), findsOneWidget);
    });

    testWidgets('disabled field is skipped by validation', (tester) async {
      final form = await pumpForm(tester, const MmNrcFormField(enabled: false));
      expect(form.currentState!.validate(), isTrue);
    });
  });

  group('controller', () {
    testWidgets('text setter parses and notifies once', (tester) async {
      final values = <MmNrcValue?>[];
      final controller = MmNrcController();
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        MmNrcFormField(controller: controller, onChanged: values.add),
      );
      controller.text = '၁၂/လမန(နိုင်)၁၂၃၄၅၆';
      await tester.pump();
      expect(values, [sampleNrc]);
      expect(find.text('LAMANA'), findsOneWidget);
      expect(fieldText(tester), '123456');
    });

    testWidgets('typing updates the controller', (tester) async {
      final controller = MmNrcController(sampleNrc);
      addTearDown(controller.dispose);
      await pumpApp(tester, MmNrcFormField(controller: controller));
      await tester.enterText(numberField(), '999999');
      expect(controller.nrc?.number, '999999');
    });
  });

  group('states', () {
    testWidgets('read-only shows values without menus', (tester) async {
      await pumpApp(
        tester,
        MmNrcFormField(initialValue: sampleNrc, readOnly: true),
      );
      expect(find.byType(DropdownMenu<int>), findsNothing);
      expect(find.text('LAMANA'), findsOneWidget);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.readOnly, isTrue);
    });

    testWidgets('disabled disables every part', (tester) async {
      await pumpApp(tester, const MmNrcFormField(enabled: false));
      final menus = tester.widgetList<DropdownMenu<int>>(
        find.byType(DropdownMenu<int>),
      );
      expect(menus.every((m) => m.enabled == false), isTrue);
      expect(tester.widget<TextField>(numberField()).enabled, isFalse);
    });
  });

  group('localization', () {
    testWidgets('Myanmar labels, names and digits', (tester) async {
      await pumpApp(
        tester,
        MmNrcFormField(initialValue: sampleNrc, locale: MmNrcLocale.myanmar),
      );
      expect(find.text('မြို့နယ်'), findsWidgets);
      expect(find.text('၁၂'), findsOneWidget);
      expect(find.text('လမန'), findsOneWidget);
      expect(find.text('နိုင်'), findsOneWidget);
      expect(fieldText(tester), '၁၂၃၄၅၆');
    });

    testWidgets('Myanmar validation message', (tester) async {
      final key = GlobalKey<FormState>();
      await pumpApp(
        tester,
        Form(
          key: key,
          child: const MmNrcFormField(locale: MmNrcLocale.myanmar),
        ),
      );
      key.currentState!.validate();
      await tester.pump();
      expect(find.text('မှတ်ပုံတင်အမှတ် ထည့်ပါ'), findsOneWidget);
    });

    testWidgets('custom localizations override labels', (tester) async {
      await pumpApp(
        tester,
        const MmNrcFormField(localizations: _CustomLabels()),
      );
      expect(find.text('Region'), findsWidgets);
      expect(find.text('State/Region'), findsNothing);
    });
  });

  group('layout', () {
    double top(WidgetTester tester, Type type) =>
        tester.getTopLeft(find.byType(type)).dy;

    testWidgets('one row on wide screens', (tester) async {
      await pumpApp(tester, const MmNrcFormField(), size: desktop);
      expect(
        top(tester, MmNrcDropdown<StateDivision>),
        top(tester, MmNrcInput),
      );
    });

    testWidgets('two rows on phones', (tester) async {
      await pumpApp(tester, const MmNrcFormField());
      expect(
        top(tester, MmNrcInput),
        greaterThan(top(tester, MmNrcDropdown<StateDivision>)),
      );
      expect(top(tester, MmNrcDropdown<Types>), top(tester, MmNrcInput));
    });
  });

  group('theme', () {
    OutlineInputBorder focusedBorder(WidgetTester tester) =>
        tester.widget<TextField>(numberField()).decoration!.focusedBorder!
            as OutlineInputBorder;

    testWidgets('inherits the app seed color', (tester) async {
      final theme = ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      );
      await pumpApp(tester, const MmNrcFormField(), theme: theme);
      expect(focusedBorder(tester).borderSide.color, theme.colorScheme.primary);
    });

    testWidgets('dark mode uses the dark scheme', (tester) async {
      final theme = ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      );
      await pumpApp(tester, const MmNrcFormField(), theme: theme);
      expect(focusedBorder(tester).borderSide.color, theme.colorScheme.primary);
    });

    testWidgets('MmNrcTheme and widget theme override colors and radius', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const MmNrcTheme(
          data: MmNrcThemeData(primaryColor: Colors.green, borderRadius: 20),
          child: MmNrcFormField(
            theme: MmNrcThemeData(primaryColor: Colors.red),
          ),
        ),
      );
      final border = focusedBorder(tester);
      expect(border.borderSide.color, Colors.red);
      expect(border.borderRadius, BorderRadius.circular(20));
    });

    testWidgets('decoration overrides fill and radius', (tester) async {
      await pumpApp(
        tester,
        const MmNrcFormField(
          decoration: MmNrcDecoration(
            labelText: 'NRC Number',
            hintText: 'Enter NRC number',
            borderRadius: 12,
            filled: true,
          ),
        ),
      );
      expect(find.text('NRC Number'), findsOneWidget);
      final decoration = tester.widget<TextField>(numberField()).decoration!;
      expect(decoration.filled, isTrue);
      expect(decoration.hintText, 'Enter NRC number');
      expect(
        (decoration.focusedBorder! as OutlineInputBorder).borderRadius,
        BorderRadius.circular(12),
      );
    });

    testWidgets('MmNrcTheme platform override renders Cupertino', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const MmNrcTheme(
          platform: MmNrcPlatform.cupertino,
          child: MmNrcFormField(),
        ),
      );
      expect(find.byType(DropdownMenu<int>), findsNothing);
      expect(find.byType(CupertinoTextField), findsOneWidget);
    });
  });
}

class _CustomLabels extends MmNrcEnglishLocalizations {
  const _CustomLabels();

  @override
  String get stateLabel => 'Region';
}
