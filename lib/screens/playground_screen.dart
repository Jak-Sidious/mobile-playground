import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playground_provider.dart';
import '../widgets/command_input_field.dart';
import '../widgets/command_history.dart';
import '../widgets/customizable_profile_card.dart';

class PlaygroundScreen extends StatelessWidget {
  const PlaygroundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Flutter Mobile Playground',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Consumer<PlaygroundProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: const Icon(Icons.info_outline),
                onPressed: () => _showAboutDialog(context, provider),
              );
            },
          ),
          Consumer<PlaygroundProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => _showResetDialog(context, provider),
              );
            },
          ),
        ],
      ),
      body: Consumer<PlaygroundProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              if (provider.lastMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color:
                        provider.lastCommand?.isSuccessful == true
                            ? Colors.green.shade100
                            : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          provider.lastCommand?.isSuccessful == true
                              ? Colors.green
                              : Colors.red,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        provider.lastCommand?.isSuccessful == true
                            ? Icons.check_circle
                            : Icons.error,
                        color:
                            provider.lastCommand?.isSuccessful == true
                                ? Colors.green
                                : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          provider.lastMessage!,
                          style: TextStyle(
                            color:
                                provider.lastCommand?.isSuccessful == true
                                    ? Colors.green.shade800
                                    : Colors.red.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: provider.clearMessage,
                        iconSize: 20,
                      ),
                    ],
                  ),
                ),
              if (provider.lastMessage != null) const SizedBox(height: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const CustomizableProfileCard(
                        showStats: true,
                        showQuickActions: true,
                        avatarIcon: Icons.account_circle,
                      ),
                      const SizedBox(height: 16),
                      const CommandInputField(
                        hintText:
                            'Enter a command (e.g., "make background red")',
                        showSuggestions: true,
                        showHistory: true,
                        enableVoiceInput: true,
                        enableAutocomplete: true,
                      ),
                      const SizedBox(height: 16),
                      Expanded(child: CommandHistoryWidget()),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAboutDialog(BuildContext context, PlaygroundProvider provider) {
    final stats = provider.statistics;
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('About Flutter Playground'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A natural language UI playground for Flutter.'),
                const SizedBox(height: 16),
                const Text(
                  'Statistics:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...stats.entries.map((entry) {
                  final typeName =
                      entry.key
                          .replaceAll(RegExp(r'([A-Z])'), ' \$1')
                          .toLowerCase();
                  return Text(
                    '${typeName[0].toUpperCase() + typeName.substring(1)}: ${entry.value}',
                  );
                }),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  void _showResetDialog(BuildContext context, PlaygroundProvider provider) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Reset Configuration'),
            content: const Text(
              'This will reset all settings to default and clear command history. Are you sure?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  provider.resetConfiguration();
                  Navigator.of(context).pop();
                },
                child: const Text('Reset'),
              ),
            ],
          ),
    );
  }
}
