import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

/// Phone and desktop viewport sizes (logical pixels).
const phone = Size(400, 800);
const desktop = Size(1280, 800);

/// Pumps [child] in a MaterialApp at [size] with [platform].
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  TargetPlatform platform = TargetPlatform.android,
  Size size = phone,
  ThemeData? theme,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: (theme ?? ThemeData()).copyWith(platform: platform),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

/// A sample NRC.
final sampleNrc = MmNrcValue.parse('12/LAMANA(N)123456');

/// Finds the text field inside an [MmNrcInput], either design language.
Finder numberField() => find.descendant(
  of: find.byType(MmNrcInput),
  matching: find.byWidgetPredicate(
    (w) => w is TextField || w is CupertinoTextField,
  ),
);

/// Current text of the [MmNrcInput] field (first one if several).
String fieldText(WidgetTester tester) {
  final widget = tester.widget(numberField().first);
  return widget is TextField
      ? widget.controller!.text
      : (widget as CupertinoTextField).controller!.text;
}
