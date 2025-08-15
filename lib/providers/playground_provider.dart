import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ui_configuration.dart';
import '../models/command_result.dart';
import '../services/hardcoded_command_processor.dart';
import '../utils/constants.dart';

class PlaygroundProvider extends ChangeNotifier {
  UIConfiguration _config = const UIConfiguration();
  final CommandHistory _commandHistory = CommandHistory();
  String? _lastMessage;
  bool _isProcessing = false;

  UIConfiguration get config => _config;
  CommandHistory get commandHistory => _commandHistory;
  String? get lastMessage => _lastMessage;
  bool get isProcessing => _isProcessing;

  PlaygroundProvider() {
    _loadConfiguration();
  }

  Future<void> _loadConfiguration() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final configJson = prefs.getString(AppConstants.configKey);
      if (configJson != null) {
        final configMap = json.decode(configJson);
        _config = UIConfiguration.fromJson(configMap);
      }

      final historyJson = prefs.getString(AppConstants.historyKey);
      if (historyJson != null) {
        final historyList = json.decode(historyJson) as List;
        for (final item in historyList) {
          _commandHistory.add(CommandResult.fromJson(item));
        }
      }
    } catch (e) {
      debugPrint('Error loading configuration: $e');
    }
    notifyListeners();
  }

  Future<void> _saveConfiguration() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.configKey,
        json.encode(_config.toJson()),
      );

      final historyList =
          _commandHistory.all.map((result) => result.toJson()).toList();
      await prefs.setString(AppConstants.historyKey, json.encode(historyList));
    } catch (e) {
      debugPrint('Error saving configuration: $e');
    }
  }

  Future<void> processCommand(String command) async {
    if (command.trim().isEmpty) return;

    _isProcessing = true;
    _lastMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 100));

    final result = HardcodedCommandProcessor.processCommand(command, _config);
    _commandHistory.add(result);

    if (result.isSuccessful) {
      final newConfig = HardcodedCommandProcessor.applyCommand(result, _config);
      if (newConfig != _config) {
        _config = newConfig;
        await _saveConfiguration();
      }
    }

    _lastMessage = result.message;
    _isProcessing = false;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 3));
    if (_lastMessage == result.message) {
      _lastMessage = null;
      notifyListeners();
    }
  }

  Future<void> resetConfiguration() async {
    _config = const UIConfiguration();
    _commandHistory.clear();
    await _saveConfiguration();
    _lastMessage = 'Configuration reset to defaults';
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));
    if (_lastMessage == 'Configuration reset to defaults') {
      _lastMessage = null;
      notifyListeners();
    }
  }

  void clearMessage() {
    _lastMessage = null;
    notifyListeners();
  }

  void clearHistory() {
    _commandHistory.clear();
    _saveConfiguration();
    notifyListeners();
  }

  Map<String, int> get statistics {
    final stats = _commandHistory.commandTypeStats;
    return {
      'totalCommands': _commandHistory.length,
      'successfulCommands': _commandHistory.successful.length,
      'failedCommands': _commandHistory.failed.length,
      'backgroundChanges': stats[CommandType.backgroundColor] ?? 0,
      'textSizeChanges': stats[CommandType.textSize] ?? 0,
      'positionChanges': stats[CommandType.position] ?? 0,
      'nameChanges': stats[CommandType.nameChange] ?? 0,
      'resets': stats[CommandType.reset] ?? 0,
    };
  }

  double get successRate => _commandHistory.successRate;

  List<String> getSuggestions() {
    return HardcodedCommandProcessor.getSuggestions();
  }

  String getHelpText() {
    return HardcodedCommandProcessor.getHelpText();
  }

  CommandResult? get lastCommand => _commandHistory.lastResult;
}
