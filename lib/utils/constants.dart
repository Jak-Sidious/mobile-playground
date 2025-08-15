import 'package:flutter/material.dart';

class AppConstants {
  static const String appTitle = 'Flutter Mobile Playground';
  static const String defaultDisplayName = 'Flutter Playground';

  static const Map<String, Color> colorMap = {
    'red': Colors.red,
    'blue': Colors.blue,
    'green': Colors.green,
    'purple': Colors.purple,
    'orange': Colors.orange,
    'yellow': Colors.yellow,
    'pink': Colors.pink,
    'black': Colors.black,
    'white': Colors.white,
  };

  static const Map<String, double> textSizeMap = {
    'tiny': 12.0,
    'small': 16.0,
    'medium': 20.0,
    'large': 24.0,
    'huge': 32.0,
  };

  static const List<String> validPositions = ['top', 'center', 'bottom'];

  static const String configKey = 'ui_configuration';
  static const String historyKey = 'command_history';
}

class RegexPatterns {
  static final backgroundColorPattern = RegExp(
    r'\b(?:make|change|set)\s+(?:the\s+)?background\s+(?:color\s+)?(?:to\s+)?(red|blue|green|purple|orange|yellow|pink|black|white)\b',
    caseSensitive: false,
  );

  static final colorOnlyPattern = RegExp(
    r'\b(red|blue|green|purple|orange|yellow|pink|black|white)\b',
    caseSensitive: false,
  );

  static final textSizePattern = RegExp(
    r'\b(?:make|change|set)\s+(?:the\s+)?(?:text|font)\s+(?:size\s+)?(?:to\s+)?(tiny|small|medium|large|huge)\b',
    caseSensitive: false,
  );

  static final sizeOnlyPattern = RegExp(
    r'\b(tiny|small|medium|large|huge)\s*(?:text|size)?\b',
    caseSensitive: false,
  );

  static final positionPattern = RegExp(
    r'\b(?:move|put|place)\s+(?:(?:the\s+)?(?:text|content)\s+)?(?:to\s+(?:the\s+)?)?(top|center|bottom)\b',
    caseSensitive: false,
  );

  static final positionOnlyPattern = RegExp(
    r'\b(top|center|bottom)\b',
    caseSensitive: false,
  );

  static final nameChangePattern = RegExp(
    r'\b(?:change|set|rename)\s+(?:the\s+)?(?:name|title|text)\s+(?:to\s+)?["\x27]?([^"\x27]+?)["\x27]?\s*',
    caseSensitive: false,
  );

  static final resetPattern = RegExp(
    r'\b(?:reset|clear|default|restore)\b',
    caseSensitive: false,
  );
}
