enum CommandType {
  backgroundColor,
  textSize,
  position,
  nameChange,
  reset,
  unknown,
}

class CommandResult {
  final CommandType type;
  final String originalCommand;
  final bool isSuccessful;
  final String message;
  final Map<String, dynamic>? data;
  final DateTime timestamp;

  CommandResult({
    required this.type,
    required this.originalCommand,
    required this.isSuccessful,
    required this.message,
    this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  CommandResult.success({
    required CommandType type,
    required String originalCommand,
    required String message,
    Map<String, dynamic>? data,
  }) : this(
         type: type,
         originalCommand: originalCommand,
         isSuccessful: true,
         message: message,
         data: data,
       );

  CommandResult.failure({
    required CommandType type,
    required String originalCommand,
    required String message,
    Map<String, dynamic>? data,
  }) : this(
         type: type,
         originalCommand: originalCommand,
         isSuccessful: false,
         message: message,
         data: data,
       );

  CommandResult.unknown(String originalCommand)
    : this(
        type: CommandType.unknown,
        originalCommand: originalCommand,
        isSuccessful: false,
        message: 'Command not recognized. Try "help" for available commands.',
      );

  Map<String, dynamic> toJson() {
    return {
      'type': type.toString(),
      'originalCommand': originalCommand,
      'isSuccessful': isSuccessful,
      'message': message,
      'data': data,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory CommandResult.fromJson(Map<String, dynamic> json) {
    return CommandResult(
      type: CommandType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => CommandType.unknown,
      ),
      originalCommand: json['originalCommand'],
      isSuccessful: json['isSuccessful'],
      message: json['message'],
      data: json['data'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommandResult &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          originalCommand == other.originalCommand &&
          isSuccessful == other.isSuccessful &&
          message == other.message;

  @override
  int get hashCode =>
      type.hashCode ^
      originalCommand.hashCode ^
      isSuccessful.hashCode ^
      message.hashCode;
}

class CommandHistory {
  final List<CommandResult> _history = [];
  final int maxHistorySize;

  CommandHistory({this.maxHistorySize = 50});

  void add(CommandResult result) {
    _history.add(result);
    if (_history.length > maxHistorySize) {
      _history.removeAt(0);
    }
  }

  List<CommandResult> get all => List.unmodifiable(_history);

  List<CommandResult> get successful =>
      _history.where((result) => result.isSuccessful).toList();

  List<CommandResult> get failed =>
      _history.where((result) => !result.isSuccessful).toList();

  List<CommandResult> getByType(CommandType type) =>
      _history.where((result) => result.type == type).toList();

  CommandResult? get lastResult => _history.isEmpty ? null : _history.last;

  void clear() => _history.clear();

  bool get isEmpty => _history.isEmpty;

  int get length => _history.length;

  Map<CommandType, int> get commandTypeStats {
    final stats = <CommandType, int>{};
    for (final result in _history) {
      stats[result.type] = (stats[result.type] ?? 0) + 1;
    }
    return stats;
  }

  double get successRate {
    if (_history.isEmpty) return 0.0;
    final successCount = successful.length;
    return successCount / _history.length;
  }
}
