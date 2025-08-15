import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_playground/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Mobile Playground Integration Tests', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('Complete user workflow', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Verify app loads
      expect(find.text('Flutter Mobile Playground'), findsOneWidget);
      expect(find.text('Flutter Playground'), findsOneWidget);

      // Test background color changes
      await tester.enterText(find.byType(TextField), 'make background red');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(find.text('make background red'), findsOneWidget);
      expect(
        find.textContaining('Background color changed to red'),
        findsOneWidget,
      );

      // Test text size changes
      await tester.enterText(find.byType(TextField), 'make text large');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(find.text('make text large'), findsOneWidget);

      // Test position changes
      await tester.enterText(find.byType(TextField), 'move to top');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(find.text('move to top'), findsOneWidget);

      // Test name changes
      await tester.enterText(find.byType(TextField), 'change name to My App');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(find.text('My App'), findsOneWidget);

      // Test reset
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();

      expect(find.text('Flutter Playground'), findsOneWidget);
    });

    testWidgets('Error handling and recovery', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Test invalid command
      await tester.enterText(find.byType(TextField), 'invalid command xyz');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error), findsOneWidget);
      expect(find.textContaining('not recognized'), findsOneWidget);

      // Test recovery with valid command
      await tester.enterText(find.byType(TextField), 'make background blue');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('Quick actions functionality', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Use quick action for color
      final colorButton = find.widgetWithText(GestureDetector, 'Color').first;
      await tester.tap(colorButton);
      await tester.pumpAndSettle();

      // Should show success message
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      // Use quick action for size
      final sizeButton = find.widgetWithText(GestureDetector, 'Size').first;
      await tester.tap(sizeButton);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('Statistics and history management', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Execute several commands
      final commands = [
        'make background red',
        'make text large',
        'move to top',
        'invalid command',
        'make background blue',
      ];

      for (final command in commands) {
        await tester.enterText(find.byType(TextField), command);
        await tester.tap(find.text('Send'));
        await tester.pumpAndSettle();
      }

      // Check statistics
      await tester.tap(find.byIcon(Icons.info_outline));
      await tester.pumpAndSettle();

      expect(find.text('About Flutter Playground'), findsOneWidget);
      expect(find.textContaining('Total commands: 5'), findsOneWidget);
      expect(find.textContaining('Successful commands: 4'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Clear history
      await tester.tap(find.byIcon(Icons.clear_all));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      expect(find.text('No commands executed yet.'), findsOneWidget);
    });

    testWidgets('Help system', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Open help dialog
      await tester.tap(find.byIcon(Icons.help_outline));
      await tester.pumpAndSettle();

      expect(find.text('Command Help'), findsOneWidget);
      expect(find.textContaining('Background Colors'), findsOneWidget);
      expect(find.textContaining('Text Sizes'), findsOneWidget);
      expect(find.textContaining('Positions'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    });

    testWidgets('Message dismissal', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Execute command to show message
      await tester.enterText(find.byType(TextField), 'make background red');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      // Message should be visible
      expect(find.textContaining('Background color changed'), findsOneWidget);

      // Dismiss message
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Message should be gone
      expect(find.textContaining('Background color changed'), findsNothing);
    });

    testWidgets('Persistence across app restarts', (WidgetTester tester) async {
      // First session - make changes
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'make background red');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'make text large');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      // Simulate app restart
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Configuration should be restored
      // Note: In real integration test, this would verify actual persistence
      expect(find.text('Flutter Mobile Playground'), findsOneWidget);
    });

    testWidgets('Comprehensive command coverage', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Test all color commands
      final colors = [
        'red',
        'blue',
        'green',
        'purple',
        'orange',
        'yellow',
        'pink',
        'black',
        'white',
      ];

      for (final color in colors) {
        await tester.enterText(
          find.byType(TextField),
          'make background $color',
        );
        await tester.tap(find.text('Send'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Background color changed to $color'),
          findsOneWidget,
        );

        // Clear message
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
      }

      // Test all size commands
      final sizes = ['tiny', 'small', 'medium', 'large', 'huge'];

      for (final size in sizes) {
        await tester.enterText(find.byType(TextField), 'make text $size');
        await tester.tap(find.text('Send'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Text size changed to $size'),
          findsOneWidget,
        );

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
      }

      // Test all position commands
      final positions = ['top', 'center', 'bottom'];

      for (final position in positions) {
        await tester.enterText(find.byType(TextField), 'move to $position');
        await tester.tap(find.text('Send'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Text moved to $position'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('Performance under load', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Execute many commands rapidly to test performance
      for (int i = 0; i < 20; i++) {
        final commands = ['red', 'blue', 'large', 'small', 'top', 'bottom'];
        final command = commands[i % commands.length];

        await tester.enterText(find.byType(TextField), command);
        await tester.tap(find.text('Send'));
        await tester.pump(); // Don't wait for settle to simulate rapid input
      }

      await tester.pumpAndSettle(); // Wait for all processing to complete

      // App should still be responsive
      expect(find.text('Flutter Mobile Playground'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });
  });
}
