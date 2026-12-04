import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voice_calculator/main.dart';

void main() {
  testWidgets('Home Calculator starts clean at 0 and computes keypad math', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const VoiceCalculatorApp());

    expect(find.text('1,475'), findsNothing);
    expect(find.text('0'), findsNWidgets(3)); // expression + result + keypad '0'
    expect(find.text('Tap or say ‘Hey Calc’'), findsOneWidget);

    await tester.tap(find.text('2'));
    await tester.tap(find.text('5'));
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.tap(find.text('4'));
    await tester.tap(find.text('='));
    await tester.pump();

    expect(find.text('100'), findsOneWidget);

    // Check that calculation is recorded in Voice History
    await tester.tap(find.byIcon(Icons.history_rounded));
    await tester.pump();
    expect(find.text('Voice History'), findsOneWidget);
    expect(find.text('= 100'), findsOneWidget);
  });

  testWidgets('Navigates to Active Voice Listening, Convert Hub, and empty Voice History', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const VoiceCalculatorApp());

    // Open Voice History when empty (no default items)
    await tester.tap(find.byIcon(Icons.history_rounded));
    await tester.pump();
    expect(find.text('Voice History'), findsOneWidget);
    expect(
      find.text('No matching voice calculations yet. Tap the glowing mic below to speak one!'),
      findsOneWidget,
    );

    // Return to keypad via bottom dock
    await tester.tap(find.byIcon(Icons.apps_rounded));
    await tester.pump();

    // Open Active Voice Listening screen
    await tester.tap(find.text('Tap or say ‘Hey Calc’'));
    await tester.pump();
    expect(find.text('Listening...'), findsOneWidget);

    // Close listening overlay
    final closeBtn = find.byIcon(Icons.close_rounded).last;
    await tester.ensureVisible(closeBtn);
    await tester.tap(closeBtn);
    await tester.pump();

    // Switch to Convert Hub
    await tester.tap(find.text('Convert'));
    await tester.pump();
    expect(find.text('Quick Height: Feet + Inches → cm'), findsOneWidget);

    // Open Voice Guide and try an example phrase
    await tester.tap(find.byIcon(Icons.help_outline_rounded));
    await tester.pump();
    expect(find.text('Voice Guide'), findsOneWidget);
    expect(find.text('How to Use Voice Commands'), findsOneWidget);

    final phraseFinder = find.text('“5 feet 8 inches in cm”');
    await tester.scrollUntilVisible(
      phraseFinder,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.timedDrag(
      find.byType(Scrollable).last,
      const Offset(0, -90),
      const Duration(milliseconds: 500),
    );
    await tester.pump();
    await tester.tap(phraseFinder);
    await tester.pump();
    expect(find.text('Listening...'), findsOneWidget);
    expect(find.text('= 172.72 cm'), findsOneWidget);
  });
}
