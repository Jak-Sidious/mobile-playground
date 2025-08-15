import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playground_provider.dart';
import '../models/command_result.dart';

class CommandHistoryWidget extends StatelessWidget {
  const CommandHistoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaygroundProvider>(
      builder: (context, provider, child) {
        final history = provider.commandHistory;

        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.history),
                    const SizedBox(width: 8),
                    const Text(
                      'Command History',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    if (history.length > 0) ...[
                      Text(
                        '${history.length} commands',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.clear_all),
                        onPressed: () => _showClearDialog(context, provider),
                        tooltip: 'Clear History',
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child:
                    history.isEmpty
                        ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 48,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No commands executed yet.',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Try saying "make background red" or "large text"',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                        : ListView.builder(
                          itemCount: history.length,
                          reverse: true,
                          itemBuilder: (context, index) {
                            final result =
                                history.all[history.length - 1 - index];
                            return _buildHistoryItem(context, result);
                          },
                        ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryItem(BuildContext context, CommandResult result) {
    final isSuccess = result.isSuccessful;
    final color = isSuccess ? Colors.green : Colors.red;
    final timeAgo = _getTimeAgo(result.timestamp);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(
            _getIconForCommandType(result.type),
            color: color,
            size: 16,
          ),
        ),
        title: Text(
          result.originalCommand,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
        ),
        subtitle: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              size: 12,
              color: color,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                result.message,
                style: TextStyle(fontSize: 12, color: color),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              timeAgo,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                _buildDetailRow(
                  'Type',
                  _getCommandTypeDisplayName(result.type),
                ),
                _buildDetailRow('Status', isSuccess ? 'Success' : 'Failed'),
                _buildDetailRow(
                  'Time',
                  result.timestamp.toString().split('.')[0],
                ),
                if (result.data != null && result.data!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Data:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  ...result.data!.entries.map(
                    (entry) =>
                        _buildDetailRow(entry.key, entry.value.toString()),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 11))),
        ],
      ),
    );
  }

  IconData _getIconForCommandType(CommandType type) {
    switch (type) {
      case CommandType.backgroundColor:
        return Icons.palette;
      case CommandType.textSize:
        return Icons.format_size;
      case CommandType.position:
        return Icons.open_with;
      case CommandType.nameChange:
        return Icons.edit;
      case CommandType.reset:
        return Icons.refresh;
      case CommandType.unknown:
        return Icons.help_outline;
    }
  }

  String _getCommandTypeDisplayName(CommandType type) {
    switch (type) {
      case CommandType.backgroundColor:
        return 'Background Color';
      case CommandType.textSize:
        return 'Text Size';
      case CommandType.position:
        return 'Position';
      case CommandType.nameChange:
        return 'Name Change';
      case CommandType.reset:
        return 'Reset';
      case CommandType.unknown:
        return 'Unknown';
    }
  }

  String _getTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  void _showClearDialog(BuildContext context, PlaygroundProvider provider) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Clear History'),
            content: const Text(
              'Are you sure you want to clear all command history?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  provider.clearHistory();
                  Navigator.of(context).pop();
                },
                child: const Text('Clear'),
              ),
            ],
          ),
    );
  }
}
