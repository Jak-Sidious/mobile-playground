import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_playground/main.dart';
import 'package:mobile_playground/providers/playground_provider.dart';
import 'package:mobile_playground/widgets/playground_display.dart';
import 'package:mobile_playground/widgets/command_input_field.dart';
import 'package:mobile_playground/widgets/command_history.dart';
import 'package:mobile_playground/widgets/customizable_profile_card.dart';
import 'package:mobile_playground/screens/playground_screen.dart';

void main() {
  group('Widget Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('MyApp should create app with provider', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.byType(PlaygroundScreen), findsOneWidget);
      expect(
        find.byType(ChangeNotifierProvider<PlaygroundProvider>),
        findsOneWidget,
      );
    });

    testWidgets('PlaygroundScreen should display all main components', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => PlaygroundProvider(),
          child: MaterialApp(home: const PlaygroundScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Flutter Mobile Playground'), findsOneWidget);
      expect(find.byType(PlaygroundDisplay), findsOneWidget);
      expect(find.byType(CommandInputField), findsOneWidget);
      expect(find.byType(CommandHistoryWidget), findsOneWidget);
      expect(find.byType(CustomizableProfileCard), findsOneWidget);
    });

    testWidgets('PlaygroundDisplay should show current configuration', (
      WidgetTester tester,
    ) async {
      final provider = PlaygroundProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(home: Scaffold(body: const PlaygroundDisplay())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Flutter Playground'), findsOneWidget);
      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('CommandInputField should accept input and submit commands', (
      WidgetTester tester,
    ) async {
      final provider = PlaygroundProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(home: Scaffold(body: const CommandInputField())),
        ),
      );
      await tester.pumpAndSettle();

      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);

      await tester.enterText(textField, 'make background red');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(provider.config.backgroundColor, Colors.red);
    });

    testWidgets('CommandHistoryWidget should display command history', (
      WidgetTester tester,
    ) async {
      final provider = PlaygroundProvider();
      await provider.processCommand('make background red');

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(
            home: Scaffold(body: const CommandHistoryWidget()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Command History'), findsOneWidget);
      expect(find.text('make background red'), findsOneWidget);
    });

    testWidgets('CustomizableProfileCard should display user info and stats', (
      WidgetTester tester,
    ) async {
      final provider = PlaygroundProvider();
      await provider.processCommand('make background red');

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(
            home: Scaffold(body: const CustomizableProfileCard()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Flutter Playground'), findsOneWidget);
      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Commands'), findsOneWidget);
    });

    testWidgets('App should handle command processing end-to-end', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Find and enter command
      final textField = find.byType(TextField);
      await tester.enterText(textField, 'make background blue');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      // Verify command appears in history
      expect(find.text('make background blue'), findsOneWidget);

      // Verify success message appears
      expect(find.textContaining('Background color changed'), findsOneWidget);
    });

    testWidgets('App should show error for invalid commands', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      final textField = find.byType(TextField);
      await tester.enterText(textField, 'invalid command');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(find.text('invalid command'), findsOneWidget);
      expect(find.byIcon(Icons.error), findsOneWidget);
    });

    testWidgets('Reset button should reset configuration', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // First change background
      final textField = find.byType(TextField);
      await tester.enterText(textField, 'make background red');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      // Then reset
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();

      expect(find.textContaining('reset'), findsOneWidget);
    });

    testWidgets('Info button should show about dialog', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.info_outline));
      await tester.pumpAndSettle();

      expect(find.text('About Flutter Playground'), findsOneWidget);
      expect(find.text('Statistics:'), findsOneWidget);
    });

    testWidgets('Help button should show help dialog', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.help_outline));
      await tester.pumpAndSettle();

      expect(find.text('Command Help'), findsOneWidget);
      expect(find.textContaining('Available Commands'), findsOneWidget);
    });

    testWidgets('Profile card quick actions should work', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Find the color quick action button and tap it
      final colorButton = find.widgetWithText(GestureDetector, 'Color').first;
      await tester.tap(colorButton);
      await tester.pumpAndSettle();

      // Should cycle to red (first color)
      expect(find.textContaining('red'), findsOneWidget);
    });

    testWidgets('Command history should be clearable', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Add a command first
      final textField = find.byType(TextField);
      await tester.enterText(textField, 'make background red');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      // Clear history
      await tester.tap(find.byIcon(Icons.clear_all));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      expect(find.text('No commands executed yet.'), findsOneWidget);
    });

    testWidgets('Multiple commands should work in sequence', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      final textField = find.byType(TextField);

      // Command 1: Change background
      await tester.enterText(textField, 'make background red');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      // Command 2: Change text size
      await tester.enterText(textField, 'make text large');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      // Command 3: Change position
      await tester.enterText(textField, 'move to top');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      // All commands should be in history
      expect(find.text('make background red'), findsOneWidget);
      expect(find.text('make text large'), findsOneWidget);
      expect(find.text('move to top'), findsOneWidget);
    });

    testWidgets('App should handle rapid command input', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      final textField = find.byType(TextField);

      // Send multiple commands quickly
      final commands = ['red', 'blue', 'green', 'large', 'small'];

      for (final command in commands) {
        await tester.enterText(textField, command);
        await tester.tap(find.text('Send'));
        await tester.pump(); // Don't wait for settle
      }

      await tester.pumpAndSettle(); // Wait for all to complete

      // All commands should be processed
      for (final command in commands) {
        expect(find.text(command), findsOneWidget);
      }
    });
  });
}
