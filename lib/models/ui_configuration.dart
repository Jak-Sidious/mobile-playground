import 'package:flutter/material.dart';

class UIConfiguration {
  final Color backgroundColor;
  final double textSize;
  final String position;
  final String displayName;

  const UIConfiguration({
    this.backgroundColor = Colors.white,
    this.textSize = 20.0,
    this.position = 'center',
    this.displayName = 'Flutter Playground',
  });

  UIConfiguration copyWith({
    Color? backgroundColor,
    double? textSize,
    String? position,
    String? displayName,
  }) {
    return UIConfiguration(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      textSize: textSize ?? this.textSize,
      position: position ?? this.position,
      displayName: displayName ?? this.displayName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'backgroundColor': _colorToInt(backgroundColor),
      'textSize': textSize,
      'position': position,
      'displayName': displayName,
    };
  }

  factory UIConfiguration.fromJson(Map<String, dynamic> json) {
    return UIConfiguration(
      backgroundColor: Color(
        json['backgroundColor'] ?? _colorToInt(Colors.white),
      ),

      textSize: json['textSize']?.toDouble() ?? 20.0,
      position: json['position'] ?? 'center',
      displayName: json['displayName'] ?? 'Flutter Playground',
    );
  }

  static int _colorToInt(Color color) {
    // Handle MaterialColor by getting the primary shade (index 500)
    if (color is MaterialColor) {
      return color.shade500.value;
    }
    // For regular Color objects, use value directly
    return color.value;
  }

  MainAxisAlignment get mainAxisAlignment {
    switch (position) {
      case 'top':
        return MainAxisAlignment.start;
      case 'bottom':
        return MainAxisAlignment.end;
      case 'center':
      default:
        return MainAxisAlignment.center;
    }
  }

  Color get textColor {
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black87 : Colors.white;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UIConfiguration &&
          runtimeType == other.runtimeType &&
          backgroundColor == other.backgroundColor &&
          textSize == other.textSize &&
          position == other.position &&
          displayName == other.displayName;

  @override
  int get hashCode =>
      backgroundColor.hashCode ^
      textSize.hashCode ^
      position.hashCode ^
      displayName.hashCode;

  @override
  String toString() {
    return 'UIConfiguration{backgroundColor: $backgroundColor, textSize: $textSize, position: $position, displayName: $displayName}';
  }
}
