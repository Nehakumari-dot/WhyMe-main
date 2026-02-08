import 'package:flutter_test/flutter_test.dart';
import 'package:whyme/main.dart';

void main() {
  testWidgets('WhyMe app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const WhyMeApp());

    // Verify that the app title is displayed
    expect(find.text('WhyMe'), findsOneWidget);
    expect(find.text('Truth or Dare'), findsOneWidget);

    // Verify that the main buttons are present
    expect(find.text('Start Game'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // Test navigation to mode selection
    await tester.tap(find.text('Start Game'));
    await tester.pumpAndSettle();

    // Verify mode selection screen
    expect(find.text('Select Mode'), findsOneWidget);
    expect(find.text('Friends'), findsOneWidget);
    expect(find.text('18-'), findsOneWidget);
    expect(find.text('Adult (18+)'), findsOneWidget);
    expect(find.text('Couples'), findsOneWidget);
    expect(find.text('Family'), findsOneWidget);
  });

  testWidgets('Settings screen test', (WidgetTester tester) async {
    await tester.pumpWidget(const WhyMeApp());

    // Navigate to settings
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    // Verify settings screen elements
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Sound Effects'), findsOneWidget);
    expect(find.text('Vibration'), findsOneWidget);
    expect(find.text('Version'), findsOneWidget);
  });
}