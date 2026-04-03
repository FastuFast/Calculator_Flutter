import 'package:flutter_test/flutter_test.dart';
import 'package:calculator/main.dart';

void main() {
  testWidgets('Calculator basic operations test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CalculatorApp());

    // Initially there's a '0' button and '0' in the display, so 2 instances
    expect(find.text('0'), findsNWidgets(2));

    // Tap '1', '+', '2', '='
    await tester.tap(find.text('1'));
    await tester.pump();
    
    await tester.tap(find.text('+'));
    await tester.pump();
    
    await tester.tap(find.text('2'));
    await tester.pump();
    
    await tester.tap(find.text('='));
    await tester.pump();

    // The display should now contain '3'. Since the '3' button is also on screen,
    // we expect exactly 2 widgets with the text '3'.
    expect(find.text('3'), findsNWidgets(2));
  });
}
