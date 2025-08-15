import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playground_provider.dart';

class CommandInput extends StatefulWidget {
  const CommandInput({super.key});

  @override
  State<CommandInput> createState() => _CommandInputState();
}

class _CommandInputState extends State<CommandInput> {
  final TextEditingController _controller = TextEditingController();
  bool _showSuggestions = false;
  List<String> _filteredSuggestions = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String text) {
    final provider = Provider.of<PlaygroundProvider>(context, listen: false);
    final suggestions = provider.getSuggestions();

    if (text.isEmpty) {
      setState(() {
        _showSuggestions = false;
        _filteredSuggestions = [];
      });
    } else {
      final filtered =
          suggestions
              .where(
                (suggestion) =>
                    suggestion.toLowerCase().contains(text.toLowerCase()),
              )
              .take(5)
              .toList();

      setState(() {
        _showSuggestions = filtered.isNotEmpty;
        _filteredSuggestions = filtered;
      });
    }
  }

  void _submitCommand() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      final provider = Provider.of<PlaygroundProvider>(context, listen: false);
      provider.processCommand(text);
      _controller.clear();
      setState(() {
        _showSuggestions = false;
        _filteredSuggestions = [];
      });
    }
  }

  void _selectSuggestion(String suggestion) {
    _controller.text = suggestion;
    setState(() {
      _showSuggestions = false;
      _filteredSuggestions = [];
    });
    _submitCommand();
  }

  void _showHelp() {
    final provider = Provider.of<PlaygroundProvider>(context, listen: false);
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Command Help'),
            content: SingleChildScrollView(child: Text(provider.getHelpText())),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaygroundProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            onChanged: _onTextChanged,
                            onSubmitted: (_) => _submitCommand(),
                            enabled: !provider.isProcessing,
                            decoration: InputDecoration(
                              hintText:
                                  'Enter a command (e.g., "make background red")',
                              prefixIcon:
                                  provider.isProcessing
                                      ? const Padding(
                                        padding: EdgeInsets.all(12.0),
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      )
                                      : const Icon(Icons.chat),
                              suffixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_controller.text.isNotEmpty)
                                    IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _controller.clear();
                                        setState(() {
                                          _showSuggestions = false;
                                          _filteredSuggestions = [];
                                        });
                                      },
                                    ),
                                  IconButton(
                                    icon: const Icon(Icons.help_outline),
                                    onPressed: _showHelp,
                                  ),
                                ],
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed:
                              provider.isProcessing ? null : _submitCommand,
                          child: const Text('Send'),
                        ),
                      ],
                    ),
                    if (_showSuggestions) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxHeight: 150),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListView.builder(
                          itemCount: _filteredSuggestions.length,
                          itemBuilder: (context, index) {
                            final suggestion = _filteredSuggestions[index];
                            return ListTile(
                              dense: true,
                              leading: const Icon(
                                Icons.lightbulb_outline,
                                size: 16,
                              ),
                              title: Text(
                                suggestion,
                                style: const TextStyle(fontSize: 14),
                              ),
                              onTap: () => _selectSuggestion(suggestion),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
