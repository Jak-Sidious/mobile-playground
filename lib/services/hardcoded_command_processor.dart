import 'package:flutter/material.dart';
import '../models/command_result.dart';
import '../models/ui_configuration.dart';
import '../utils/constants.dart';

class HardcodedCommandProcessor {
  static CommandResult processCommand(
    String command,
    UIConfiguration currentConfig,
  ) {
    if (command.trim().isEmpty) {
      return CommandResult.failure(
        type: CommandType.unknown,
        originalCommand: command,
        message: 'Please enter a command',
      );
    }

    final trimmedCommand = command.trim().toLowerCase();

    if (RegexPatterns.resetPattern.hasMatch(trimmedCommand)) {
      return CommandResult.success(
        type: CommandType.reset,
        originalCommand: command,
        message: 'Settings have been reset to default',
        data: {'config': const UIConfiguration()},
      );
    }

    final backgroundColorMatch = RegexPatterns.backgroundColorPattern
        .firstMatch(trimmedCommand);
    if (backgroundColorMatch != null) {
      final colorName = backgroundColorMatch.group(1)!;
      final color = AppConstants.colorMap[colorName];
      if (color != null) {
        return CommandResult.success(
          type: CommandType.backgroundColor,
          originalCommand: command,
          message: 'Background color changed to $colorName',
          data: {'color': color, 'colorName': colorName},
        );
      }
    }

    final colorOnlyMatch = RegexPatterns.colorOnlyPattern.firstMatch(
      trimmedCommand,
    );
    if (colorOnlyMatch != null && trimmedCommand.split(' ').length <= 2) {
      final colorName = colorOnlyMatch.group(1)!;
      final color = AppConstants.colorMap[colorName];
      if (color != null) {
        return CommandResult.success(
          type: CommandType.backgroundColor,
          originalCommand: command,
          message: 'Background color changed to $colorName',
          data: {'color': color, 'colorName': colorName},
        );
      }
    }

    final textSizeMatch = RegexPatterns.textSizePattern.firstMatch(
      trimmedCommand,
    );
    if (textSizeMatch != null) {
      final sizeName = textSizeMatch.group(1)!;
      final size = AppConstants.textSizeMap[sizeName];
      if (size != null) {
        return CommandResult.success(
          type: CommandType.textSize,
          originalCommand: command,
          message: 'Text size changed to $sizeName (${size.toInt()}px)',
          data: {'size': size, 'sizeName': sizeName},
        );
      }
    }

    final sizeOnlyMatch = RegexPatterns.sizeOnlyPattern.firstMatch(
      trimmedCommand,
    );
    if (sizeOnlyMatch != null && trimmedCommand.split(' ').length <= 2) {
      final sizeName = sizeOnlyMatch.group(1)!;
      final size = AppConstants.textSizeMap[sizeName];
      if (size != null) {
        return CommandResult.success(
          type: CommandType.textSize,
          originalCommand: command,
          message: 'Text size changed to $sizeName (${size.toInt()}px)',
          data: {'size': size, 'sizeName': sizeName},
        );
      }
    }

    final positionMatch = RegexPatterns.positionPattern.firstMatch(
      trimmedCommand,
    );
    if (positionMatch != null) {
      final positionName = positionMatch.group(1)!;
      if (AppConstants.validPositions.contains(positionName)) {
        return CommandResult.success(
          type: CommandType.position,
          originalCommand: command,
          message: 'Text moved to $positionName',
          data: {'position': positionName},
        );
      }
    }

    final positionOnlyMatch = RegexPatterns.positionOnlyPattern.firstMatch(
      trimmedCommand,
    );
    if (positionOnlyMatch != null && trimmedCommand.split(' ').length <= 2) {
      final positionName = positionOnlyMatch.group(1)!;
      if (AppConstants.validPositions.contains(positionName)) {
        return CommandResult.success(
          type: CommandType.position,
          originalCommand: command,
          message: 'Text moved to $positionName',
          data: {'position': positionName},
        );
      }
    }

    final nameChangeMatch = RegexPatterns.nameChangePattern.firstMatch(command);
    if (nameChangeMatch != null) {
      final newName = nameChangeMatch.group(1)?.trim();
      if (newName != null && newName.isNotEmpty) {
        return CommandResult.success(
          type: CommandType.nameChange,
          originalCommand: command,
          message: 'Name changed to "$newName"',
          data: {'name': newName},
        );
      }
    }

    if (trimmedCommand.contains('name') ||
        trimmedCommand.contains('title') ||
        trimmedCommand.contains('text')) {
      final words = command.split(' ');
      if (words.length > 2) {
        final potentialName =
            words.skip(2).join(' ').replaceAll(RegExp(r'["\x27]'), '').trim();
        if (potentialName.isNotEmpty) {
          return CommandResult.success(
            type: CommandType.nameChange,
            originalCommand: command,
            message: 'Name changed to "$potentialName"',
            data: {'name': potentialName},
          );
        }
      }
    }

    return CommandResult.unknown(command);
  }

  static UIConfiguration applyCommand(
    CommandResult result,
    UIConfiguration currentConfig,
  ) {
    if (!result.isSuccessful || result.data == null) {
      return currentConfig;
    }

    switch (result.type) {
      case CommandType.reset:
        final resetConfig = result.data!['config'] as UIConfiguration?;
        return resetConfig ?? const UIConfiguration();

      case CommandType.backgroundColor:
        final color = result.data!['color'] as Color?;
        return color != null
            ? currentConfig.copyWith(backgroundColor: color)
            : currentConfig;

      case CommandType.textSize:
        final size = result.data!['size'] as double?;
        return size != null
            ? currentConfig.copyWith(textSize: size)
            : currentConfig;

      case CommandType.position:
        final position = result.data!['position'] as String?;
        return position != null
            ? currentConfig.copyWith(position: position)
            : currentConfig;

      case CommandType.nameChange:
        final name = result.data!['name'] as String?;
        return name != null
            ? currentConfig.copyWith(displayName: name)
            : currentConfig;

      case CommandType.unknown:
        return currentConfig;
    }
  }

  static List<String> getSuggestions() {
    return [
      'Make background red',
      'Change text size to large',
      'Move to top',
      'Set name to My App',
      'Blue background',
      'Huge text',
      'Center position',
      'Reset',
      'Change background to green',
      'Make text tiny',
      'Put text at bottom',
      'Change name to Flutter Demo',
    ];
  }

  static String getHelpText() {
    return '''
Available Commands:

Background Colors:
- "red", "blue", "green", "purple", "orange", "yellow", "pink", "black", "white"
- Examples: "make background red", "blue", "change background to green"

Text Sizes:
- "tiny" (12px), "small" (16px), "medium" (20px), "large" (24px), "huge" (32px)
- Examples: "make text large", "huge", "change text size to small"

Positions:
- "top", "center", "bottom"
- Examples: "move to top", "center", "put text at bottom"

Name Changes:
- Examples: "change name to My App", "set title to Demo", "rename to Flutter"

Reset:
- Examples: "reset", "clear", "default"
''';
  }
}
