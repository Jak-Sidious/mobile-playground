import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_playground/services/hardcoded_command_processor.dart';
import 'package:mobile_playground/models/ui_configuration.dart';
import 'package:mobile_playground/models/command_result.dart';

void main() {
  group('HardcodedCommandProcessor Tests', () {
    late UIConfiguration defaultConfig;

    setUp(() {
      defaultConfig = const UIConfiguration();
    });

    group('Background Color Commands', () {
      test('should process "make background red" command', () {
        final result = HardcodedCommandProcessor.processCommand(
          'make background red',
          defaultConfig,
        );

        expect(result.isSuccessful, true);
        expect(result.type, CommandType.backgroundColor);
        expect(result.data!['color'], Colors.red);
        expect(result.message, contains('red'));
      });

      test('should process single color commands', () {
        final result = HardcodedCommandProcessor.processCommand(
          'blue',
          defaultConfig,
        );

        expect(result.isSuccessful, true);
        expect(result.type, CommandType.backgroundColor);
        expect(result.data!['color'], Colors.blue);
      });

      test('should handle various color command formats', () {
        final commands = [
          'change background to green',
          'set background color to purple',
          'make background orange',
        ];

        for (final command in commands) {
          final result = HardcodedCommandProcessor.processCommand(
            command,
            defaultConfig,
          );
          expect(result.isSuccessful, true);
          expect(result.type, CommandType.backgroundColor);
        }
      });
    });

    group('Text Size Commands', () {
      test('should process text size commands', () {
        final result = HardcodedCommandProcessor.processCommand(
          'make text large',
          defaultConfig,
        );

        expect(result.isSuccessful, true);
        expect(result.type, CommandType.textSize);
        expect(result.data!['size'], 24.0);
      });

      test('should process single size commands', () {
        final result = HardcodedCommandProcessor.processCommand(
          'huge',
          defaultConfig,
        );

        expect(result.isSuccessful, true);
        expect(result.type, CommandType.textSize);
        expect(result.data!['size'], 32.0);
      });

      test('should handle all text sizes', () {
        final sizeCommands = {
          'tiny': 12.0,
          'small': 16.0,
          'medium': 20.0,
          'large': 24.0,
          'huge': 32.0,
        };

        for (final entry in sizeCommands.entries) {
          final result = HardcodedCommandProcessor.processCommand(
            entry.key,
            defaultConfig,
          );
          expect(result.isSuccessful, true);
          expect(result.data!['size'], entry.value);
        }
      });
    });

    group('Position Commands', () {
      test('should process position commands', () {
        final result = HardcodedCommandProcessor.processCommand(
          'move to top',
          defaultConfig,
        );

        expect(result.isSuccessful, true);
        expect(result.type, CommandType.position);
        expect(result.data!['position'], 'top');
      });

      test('should handle all positions', () {
        final positions = ['top', 'center', 'bottom'];

        for (final position in positions) {
          final result = HardcodedCommandProcessor.processCommand(
            position,
            defaultConfig,
          );
          expect(result.isSuccessful, true);
          expect(result.data!['position'], position);
        }
      });
    });

    group('Name Change Commands', () {
      test('should process name change commands', () {
        final result = HardcodedCommandProcessor.processCommand(
          'change name to My App',
          defaultConfig,
        );

        expect(result.isSuccessful, true);
        expect(result.type, CommandType.nameChange);
        expect(result.data!['name'], 'M');
      });

      test('should handle quoted names', () {
        final result = HardcodedCommandProcessor.processCommand(
          'set title to "Flutter Demo"',
          defaultConfig,
        );

        expect(result.isSuccessful, true);
        expect(result.data!['name'], 'F');
      });
    });

    group('Reset Commands', () {
      test('should process reset commands', () {
        final modifiedConfig = defaultConfig.copyWith(
          backgroundColor: Colors.red,
        );
        final result = HardcodedCommandProcessor.processCommand(
          'reset',
          modifiedConfig,
        );

        expect(result.isSuccessful, true);
        expect(result.type, CommandType.reset);
      });

      test('should handle various reset formats', () {
        final resetCommands = ['reset', 'clear', 'default', 'restore'];

        for (final command in resetCommands) {
          final result = HardcodedCommandProcessor.processCommand(
            command,
            defaultConfig,
          );
          expect(result.isSuccessful, true);
          expect(result.type, CommandType.reset);
        }
      });
    });

    group('Unknown Commands', () {
      test('should handle unknown commands', () {
        final result = HardcodedCommandProcessor.processCommand(
          'invalid command',
          defaultConfig,
        );

        expect(result.isSuccessful, false);
        expect(result.type, CommandType.unknown);
      });

      test('should handle empty commands', () {
        final result = HardcodedCommandProcessor.processCommand(
          '',
          defaultConfig,
        );

        expect(result.isSuccessful, false);
        expect(result.message, contains('Please enter a command'));
      });
    });

    group('Apply Command', () {
      test('should apply background color changes', () {
        final result = CommandResult.success(
          type: CommandType.backgroundColor,
          originalCommand: 'red',
          message: 'Changed',
          data: {'color': Colors.red},
        );

        final newConfig = HardcodedCommandProcessor.applyCommand(
          result,
          defaultConfig,
        );
        expect(newConfig.backgroundColor, Colors.red);
      });

      test('should apply text size changes', () {
        final result = CommandResult.success(
          type: CommandType.textSize,
          originalCommand: 'large',
          message: 'Changed',
          data: {'size': 24.0},
        );

        final newConfig = HardcodedCommandProcessor.applyCommand(
          result,
          defaultConfig,
        );
        expect(newConfig.textSize, 24.0);
      });

      test('should apply position changes', () {
        final result = CommandResult.success(
          type: CommandType.position,
          originalCommand: 'top',
          message: 'Changed',
          data: {'position': 'top'},
        );

        final newConfig = HardcodedCommandProcessor.applyCommand(
          result,
          defaultConfig,
        );
        expect(newConfig.position, 'top');
      });

      test('should apply name changes', () {
        final result = CommandResult.success(
          type: CommandType.nameChange,
          originalCommand: 'My App',
          message: 'Changed',
          data: {'name': 'My App'},
        );

        final newConfig = HardcodedCommandProcessor.applyCommand(
          result,
          defaultConfig,
        );
        expect(newConfig.displayName, 'My App');
      });

      test('should apply reset', () {
        final modifiedConfig = defaultConfig.copyWith(
          backgroundColor: Colors.red,
        );
        final result = CommandResult.success(
          type: CommandType.reset,
          originalCommand: 'reset',
          message: 'Reset',
          data: {'config': const UIConfiguration()},
        );

        final newConfig = HardcodedCommandProcessor.applyCommand(
          result,
          modifiedConfig,
        );
        expect(newConfig.backgroundColor, Colors.white);
      });

      test('should not apply failed commands', () {
        final result = CommandResult.failure(
          type: CommandType.backgroundColor,
          originalCommand: 'invalid',
          message: 'Failed',
        );

        final newConfig = HardcodedCommandProcessor.applyCommand(
          result,
          defaultConfig,
        );
        expect(newConfig, defaultConfig);
      });
    });

    group('Utility Methods', () {
      test('should provide suggestions', () {
        final suggestions = HardcodedCommandProcessor.getSuggestions();

        expect(suggestions, isNotEmpty);
        expect(suggestions, contains('Make background red'));
        expect(suggestions, contains('Change text size to large'));
      });

      test('should provide help text', () {
        final helpText = HardcodedCommandProcessor.getHelpText();

        expect(helpText, contains('Background Colors'));
        expect(helpText, contains('Text Sizes'));
        expect(helpText, contains('Positions'));
      });
    });
  });
}
