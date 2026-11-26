import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

import 'helpers.dart';

/// Pumps a button that opens the picker and stores its result.
Future<List<MmNrcValue?>> pumpPickerLauncher(
  WidgetTester tester, {
  TargetPlatform platform = TargetPlatform.android,
  Size size = phone,
  MmNrcValue? initialValue,
}) async {
  final results = <MmNrcValue?>[];
  await pumpApp(
    tester,
    Builder(
      builder: (context) => TextButton(
        onPressed: () async => results.add(
          await MmNrcPicker.show(context: context, initialValue: initialValue),
        ),
        child: const Text('open'),
      ),
    ),
    platform: platform,
    size: size,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  group('MmNrcPicker.show presentation', () {
    testWidgets('Android phone: Material bottom sheet', (tester) async {
      await pumpPickerLauncher(tester);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Select NRC'), findsOneWidget);
    });

    testWidgets('iOS phone: Cupertino modal popup', (tester) async {
      await pumpPickerLauncher(tester, platform: TargetPlatform.iOS);
      expect(find.byType(CupertinoPopupSurface), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('Windows and web-wide: Material dialog', (tester) async {
      await pumpPickerLauncher(
        tester,
        platform: TargetPlatform.windows,
        size: desktop,
      );
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('macOS: Cupertino-styled centered dialog, not a sheet', (
      tester,
    ) async {
      await pumpPickerLauncher(
        tester,
        platform: TargetPlatform.macOS,
        size: desktop,
      );
      expect(find.byType(CupertinoPopupSurface), findsOneWidget);
      final surface = tester.getRect(find.byType(CupertinoPopupSurface));
      expect(surface.center.dy, closeTo(desktop.height / 2, 1));
    });
  });

  group('MmNrcPicker results', () {
    testWidgets('Done returns the structured NRC', (tester) async {
      final results = await pumpPickerLauncher(tester, initialValue: sampleNrc);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(results, [sampleNrc]);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('Done with incomplete input shows an error and stays', (
      tester,
    ) async {
      final results = await pumpPickerLauncher(tester);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter an NRC'), findsOneWidget);
      expect(results, isEmpty);
      expect(find.byType(BottomSheet), findsOneWidget);
    });

    testWidgets('Cancel returns null', (tester) async {
      final results = await pumpPickerLauncher(
        tester,
        platform: TargetPlatform.iOS,
        initialValue: sampleNrc,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(results, [null]);
    });

    testWidgets('embedded picker calls onDone', (tester) async {
      MmNrcValue? done;
      await pumpApp(
        tester,
        MmNrcPicker(initialValue: sampleNrc, onDone: (v) => done = v),
      );
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(done, sampleNrc);
    });
  });

  group('MmNrcDisplay', () {
    testWidgets('compact English and Myanmar', (tester) async {
      await pumpApp(
        tester,
        Column(
          children: [
            MmNrcDisplay(value: sampleNrc),
            MmNrcDisplay(value: sampleNrc, locale: MmNrcLocale.myanmar),
          ],
        ),
      );
      expect(find.text('12/LAMANA(N)123456'), findsOneWidget);
      expect(find.text('၁၂/လမန(နိုင်)၁၂၃၄၅၆'), findsOneWidget);
      expect(find.text('Hlaing, Yangon'), findsNothing);
    });

    testWidgets('expanded shows township and state', (tester) async {
      await pumpApp(
        tester,
        MmNrcDisplay(value: sampleNrc, layout: MmNrcDisplayLayout.expanded),
      );
      expect(find.text('Hlaing, Yangon'), findsOneWidget);
    });

    testWidgets('custom text style is applied', (tester) async {
      await pumpApp(
        tester,
        MmNrcDisplay(
          value: sampleNrc,
          style: const TextStyle(fontSize: 30, color: Colors.purple),
        ),
      );
      final text = tester.widget<SelectableText>(find.byType(SelectableText));
      expect(text.style?.fontSize, 30);
      expect(text.style?.color, Colors.purple);
    });

    testWidgets('copy writes the clipboard and confirms briefly', (
      tester,
    ) async {
      String? clipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      String? copied;
      await pumpApp(
        tester,
        MmNrcDisplay(
          value: sampleNrc,
          copyable: true,
          onCopied: (t) => copied = t,
        ),
      );
      await tester.tap(find.byTooltip('Copy'));
      await tester.pump();
      expect(clipboard, '12/LAMANA(N)123456');
      expect(copied, clipboard);
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.byIcon(Icons.copy), findsOneWidget);
    });
  });

  group('MmNrcCard', () {
    testWidgets('shows every part with labels', (tester) async {
      await pumpApp(tester, MmNrcCard(value: sampleNrc));
      expect(find.byType(Card), findsOneWidget);
      for (final text in [
        'State/Region',
        '12  Yangon',
        'Township',
        'LAMANA  Hlaing',
        'Type',
        'N',
        'Number',
        '123456',
        '12/LAMANA(N)123456',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('list on phones, grid on wide screens', (tester) async {
      double y(String text) => tester.getTopLeft(find.text(text)).dy;
      await pumpApp(
        tester,
        MmNrcCard(value: sampleNrc),
        size: const Size(380, 800),
      );
      expect(y('Township'), greaterThan(y('State/Region')));
      await pumpApp(tester, MmNrcCard(value: sampleNrc), size: desktop);
      expect(y('Township'), y('State/Region'));
      expect(y('Number'), y('Type'));
    });

    testWidgets('custom row and header builders', (tester) async {
      await pumpApp(
        tester,
        MmNrcCard(
          value: sampleNrc,
          headerBuilder: (context, value, style) => Text('ID ${value.number}'),
          rowBuilder: (context, label, value, style) => Text('$label=$value'),
        ),
      );
      expect(find.text('ID 123456'), findsOneWidget);
      expect(find.text('Type=N'), findsOneWidget);
      expect(find.text('12/LAMANA(N)123456'), findsNothing);
    });

    testWidgets('Cupertino surface instead of Material Card', (tester) async {
      await pumpApp(
        tester,
        MmNrcCard(value: sampleNrc, locale: MmNrcLocale.myanmar),
        platform: TargetPlatform.iOS,
      );
      expect(find.byType(Card), findsNothing);
      expect(find.text('၁၂/လမန(နိုင်)၁၂၃၄၅၆'), findsOneWidget);
      expect(find.text('မြို့နယ်'), findsOneWidget);
    });
  });
}
