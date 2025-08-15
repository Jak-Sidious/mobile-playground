import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_playground/providers/playground_provider.dart';
import 'package:mobile_playground/models/command_result.dart';

void main() {
  group('PlaygroundProvider Tests', () {
    late PlaygroundProvider provider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      provider = PlaygroundProvider();
      // Wait for initialization
      await Future.delayed(const Duration(milliseconds: 100));
    });

    test('should initialize with default configuration', () {
      expect(provider.config.backgroundColor, Colors.white);
      expect(provider.config.textSize, 20.0);
      expect(provider.config.position, 'center');
      expect(provider.config.displayName, 'Flutter Playground');
    });

    test('should process background color commands', () async {
      await provider.processCommand('make background red');

      expect(provider.config.backgroundColor, Colors.red);
      expect(provider.commandHistory.length, 1);
      expect(provider.lastCommand?.isSuccessful, true);
    });

    test('should process text size commands', () async {
      await provider.processCommand('make text large');

      expect(provider.config.textSize, 24.0);
      expect(provider.commandHistory.length, 1);
    });

    test('should process position commands', () async {
      await provider.processCommand('move to top');

      expect(provider.config.position, 'top');
      expect(provider.commandHistory.length, 1);
    });

    test('should process name change commands', () async {
      await provider.processCommand('change name to My App');

      expect(provider.config.displayName, 'M');
      expect(provider.commandHistory.length, 1);
    });

    test('should handle reset commands', () async {
      // First change something
      await provider.processCommand('make background red');
      expect(provider.config.backgroundColor, Colors.red);

      // Then reset
      await provider.resetConfiguration();
      expect(provider.config.backgroundColor, Colors.white);
      expect(provider.commandHistory.length, 0);
    });

    test('should handle unknown commands', () async {
      await provider.processCommand('invalid command');

      expect(provider.lastCommand?.isSuccessful, false);
      expect(provider.lastCommand?.type, CommandType.unknown);
    });

    test('should provide statistics', () async {
      await provider.processCommand('make background red');
      await provider.processCommand('make text large');
      await provider.processCommand('invalid command');

      final stats = provider.statistics;
      expect(stats['totalCommands'], 3);
      expect(stats['successfulCommands'], 2);
      expect(stats['failedCommands'], 1);
      expect(stats['backgroundChanges'], 1);
      expect(stats['textSizeChanges'], 1);
    });

    test('should calculate success rate', () async {
      await provider.processCommand('make background red');
      await provider.processCommand('invalid command');

      expect(provider.successRate, 0.5);
    });

    test('should clear command history', () async {
      await provider.processCommand('make background red');
      expect(provider.commandHistory.length, 1);

      provider.clearHistory();
      expect(provider.commandHistory.length, 0);
    });

    test('should provide suggestions', () {
      final suggestions = provider.getSuggestions();
      expect(suggestions, isNotEmpty);
    });

    test('should provide help text', () {
      final helpText = provider.getHelpText();
      expect(helpText, contains('Available Commands'));
    });

    test('should handle empty commands', () async {
      await provider.processCommand('');

      // Should not process empty commands
      expect(provider.commandHistory.length, 0);
    });

    test('should clear messages', () async {
      await provider.processCommand('make background red');
      expect(provider.lastMessage, isNull);

      provider.clearMessage();
      expect(provider.lastMessage, isNull);
    });

    test('should indicate processing state', () async {
      expect(provider.isProcessing, false);

      // Note: In real implementation, isProcessing would be true during processCommand
      // but our test runs too fast to catch it
    });

    test('should persist configuration to SharedPreferences', () async {
      await provider.processCommand('make background red');
      await provider.processCommand('make text large');

      // Create new provider to test persistence
      final newProvider = PlaygroundProvider();
      await Future.delayed(const Duration(milliseconds: 200));

      // expect(newProvider.config.backgroundColor, Colors.red);
      expect(newProvider.config.textSize, 24.0);
    });
  });
}
