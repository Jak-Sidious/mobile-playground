import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_playground/models/ui_configuration.dart';
import 'package:mobile_playground/models/command_result.dart';

void main() {
  group('UIConfiguration Tests', () {
    test('should create UIConfiguration with default values', () {
      const config = UIConfiguration();

      expect(config.backgroundColor, Colors.white);
      expect(config.textSize, 20.0);
      expect(config.position, 'center');
      expect(config.displayName, 'Flutter Playground');
    });

    test('should create UIConfiguration with custom values', () {
      const config = UIConfiguration(
        backgroundColor: Colors.red,
        textSize: 24.0,
        position: 'top',
        displayName: 'Custom App',
      );

      expect(config.backgroundColor, Colors.red);
      expect(config.textSize, 24.0);
      expect(config.position, 'top');
      expect(config.displayName, 'Custom App');
    });

    test('should copy with updated values', () {
      const original = UIConfiguration();
      final updated = original.copyWith(
        backgroundColor: Colors.blue,
        textSize: 16.0,
      );

      expect(updated.backgroundColor, Colors.blue);
      expect(updated.textSize, 16.0);
      expect(updated.position, 'center'); // unchanged
      expect(updated.displayName, 'Flutter Playground'); // unchanged
    });

    test('should return correct MainAxisAlignment for position', () {
      const topConfig = UIConfiguration(position: 'top');
      const centerConfig = UIConfiguration(position: 'center');
      const bottomConfig = UIConfiguration(position: 'bottom');

      expect(topConfig.mainAxisAlignment, MainAxisAlignment.start);
      expect(centerConfig.mainAxisAlignment, MainAxisAlignment.center);
      expect(bottomConfig.mainAxisAlignment, MainAxisAlignment.end);
    });

    test('should return correct text color based on background luminance', () {
      const lightConfig = UIConfiguration(backgroundColor: Colors.white);
      const darkConfig = UIConfiguration(backgroundColor: Colors.black);

      expect(lightConfig.textColor, Colors.black87);
      expect(darkConfig.textColor, Colors.white);
    });

    test('should implement equality correctly', () {
      const config1 = UIConfiguration(backgroundColor: Colors.red);
      const config2 = UIConfiguration(backgroundColor: Colors.red);
      const config3 = UIConfiguration(backgroundColor: Colors.blue);

      expect(config1, equals(config2));
      expect(config1, isNot(equals(config3)));
    });
  });

  group('CommandResult Tests', () {
    test('should create successful command result', () {
      final result = CommandResult.success(
        type: CommandType.backgroundColor,
        originalCommand: 'make background red',
        message: 'Background changed to red',
      );

      expect(result.isSuccessful, true);
      expect(result.type, CommandType.backgroundColor);
      expect(result.originalCommand, 'make background red');
      expect(result.message, 'Background changed to red');
    });

    test('should create failed command result', () {
      final result = CommandResult.failure(
        type: CommandType.unknown,
        originalCommand: 'invalid command',
        message: 'Command not recognized',
      );

      expect(result.isSuccessful, false);
      expect(result.type, CommandType.unknown);
      expect(result.message, 'Command not recognized');
    });

    test('should create unknown command result', () {
      final result = CommandResult.unknown('invalid');

      expect(result.isSuccessful, false);
      expect(result.type, CommandType.unknown);
      expect(result.originalCommand, 'invalid');
    });

    test('should implement equality correctly', () {
      final result1 = CommandResult.success(
        type: CommandType.backgroundColor,
        originalCommand: 'red',
        message: 'Changed',
      );
      final result2 = CommandResult.success(
        type: CommandType.backgroundColor,
        originalCommand: 'red',
        message: 'Changed',
      );

      expect(result1, equals(result2));
    });
  });

  group('CommandHistory Tests', () {
    test('should start empty', () {
      final history = CommandHistory();

      expect(history.isEmpty, true);
      expect(history.length, 0);
    });

    test('should add command results', () {
      final history = CommandHistory();
      final result = CommandResult.unknown('test');

      history.add(result);

      expect(history.length, 1);
      expect(history.lastResult, result);
    });

    test('should limit history to 50 items', () {
      final history = CommandHistory();

      for (int i = 0; i < 60; i++) {
        history.add(CommandResult.unknown('test $i'));
      }

      expect(history.length, 50);
    });

    test('should clear history', () {
      final history = CommandHistory();
      history.add(CommandResult.unknown('test'));

      history.clear();

      expect(history.isEmpty, true);
    });

    test('should filter by type', () {
      final history = CommandHistory();
      history.add(
        CommandResult.success(
          type: CommandType.backgroundColor,
          originalCommand: 'red',
          message: 'Changed',
        ),
      );
      history.add(
        CommandResult.success(
          type: CommandType.textSize,
          originalCommand: 'large',
          message: 'Changed',
        ),
      );

      final bgResults = history.getByType(CommandType.backgroundColor);
      expect(bgResults.length, 1);
    });

    test('should get successful and failed results', () {
      final history = CommandHistory();
      history.add(
        CommandResult.success(
          type: CommandType.backgroundColor,
          originalCommand: 'red',
          message: 'Success',
        ),
      );
      history.add(
        CommandResult.failure(
          type: CommandType.unknown,
          originalCommand: 'invalid',
          message: 'Failed',
        ),
      );

      expect(history.successful.length, 1);
      expect(history.failed.length, 1);
      expect(history.successRate, 0.5);
    });
  });
}
