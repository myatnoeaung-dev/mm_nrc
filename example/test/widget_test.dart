import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('example app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(
      find.text('Tap the button to print NRC utility results.'),
      findsOneWidget,
    );
  });
}
