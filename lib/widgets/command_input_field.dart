import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/playground_provider.dart';

class CommandInputField extends StatefulWidget {
  final String? hintText;
  final VoidCallback? onSubmit;
  final ValueChanged<String>? onChanged;
  final bool showSuggestions;
  final bool showHistory;
  final bool enableVoiceInput;
  final bool enableAutocomplete;
  final BorderRadius? borderRadius;
  final EdgeInsets? padding;

  const CommandInputField({
    super.key,
    this.hintText,
    this.onSubmit,
    this.onChanged,
    this.showSuggestions = true,
    this.showHistory = true,
    this.enableVoiceInput = false,
    this.enableAutocomplete = true,
    this.borderRadius,
    this.padding,
  });

  @override
  State<CommandInputField> createState() => _CommandInputFieldState();
}

class _CommandInputFieldState extends State<CommandInputField>
    with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();

  late AnimationController _pulseController;
  late AnimationController _shakeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _shakeAnimation;

  OverlayEntry? _overlayEntry;
  bool _showOverlay = false;
  String _currentInput = '';
  List<String> _suggestions = [];
  List<String> _recentCommands = [];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _focusNode.addListener(_onFocusChanged);
    _controller.addListener(_onTextChanged);
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _shakeAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _hideOverlay();
    _controller.dispose();
    _focusNode.dispose();
    _pulseController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus && widget.showSuggestions) {
      _updateSuggestions();
      showOverlay();
    } else {
      _hideOverlay();
    }
  }

  void _onTextChanged() {
    _currentInput = _controller.text;
    widget.onChanged?.call(_currentInput);

    if (widget.enableAutocomplete && _focusNode.hasFocus) {
      _updateSuggestions();
      if (_suggestions.isNotEmpty || _recentCommands.isNotEmpty) {
        showOverlay();
      } else {
        _hideOverlay();
      }
    }
  }

  void _updateSuggestions() {
    final provider = Provider.of<PlaygroundProvider>(context, listen: false);
    final allSuggestions = provider.getSuggestions();
    final history =
        provider.commandHistory.all.map((cmd) => cmd.originalCommand).toList();

    if (_currentInput.isEmpty) {
      _suggestions = allSuggestions.take(5).toList();
      _recentCommands = history.reversed.take(3).toList();
    } else {
      _suggestions = _getContextualSuggestions(_currentInput, allSuggestions);
      _recentCommands =
          history
              .where(
                (cmd) =>
                    cmd.toLowerCase().contains(_currentInput.toLowerCase()),
              )
              .take(3)
              .toList();
    }
  }

  List<String> _getContextualSuggestions(
    String input,
    List<String> allSuggestions,
  ) {
    final lowInput = input.toLowerCase();
    final suggestions = <String>[];

    if (lowInput.contains('background') || lowInput.contains('color')) {
      suggestions.addAll([
        'make background red',
        'change background to blue',
        'set background color to green',
      ]);
    }

    if (lowInput.contains('text') || lowInput.contains('size')) {
      suggestions.addAll([
        'make text large',
        'change text size to huge',
        'set text to tiny',
      ]);
    }

    if (lowInput.contains('move') || lowInput.contains('position')) {
      suggestions.addAll(['move to top', 'move to center', 'move to bottom']);
    }

    if (lowInput.contains('name') || lowInput.contains('title')) {
      suggestions.addAll([
        'change name to My App',
        'set title to Demo',
        'rename to Flutter',
      ]);
    }

    suggestions.addAll(
      allSuggestions.where((s) => s.toLowerCase().contains(lowInput)),
    );

    return suggestions.take(6).toList();
  }

  void showOverlay() {
    if (_showOverlay) return;

    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    _showOverlay = true;
  }

  void _hideOverlay() {
    if (!_showOverlay) return;

    _overlayEntry?.remove();
    _overlayEntry = null;
    _showOverlay = false;
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder:
          (context) => Positioned(
            width: size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 4),
              child: Material(
                    elevation: 8,
                    borderRadius:
                        widget.borderRadius ?? BorderRadius.circular(12),
                    child: Container(
                      constraints: const BoxConstraints(maxHeight: 200),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius:
                            widget.borderRadius ?? BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.withOpacity(0.2)),
                      ),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shrinkWrap: true,
                        itemCount: _suggestions.length + _recentCommands.length,
                        itemBuilder: (context, index) {
                          if (index < _suggestions.length) {
                            final suggestion = _suggestions[index];
                            return ListTile(
                              dense: true,
                              leading: const Icon(
                                Icons.lightbulb_outline,
                                size: 16,
                              ),
                              title: _buildHighlightedText(
                                suggestion,
                                _currentInput,
                              ),
                              onTap: () => _selectSuggestion(suggestion),
                              hoverColor: Theme.of(
                                context,
                              ).colorScheme.primary.withOpacity(0.1),
                            );
                          } else {
                            final commandIndex = index - _suggestions.length;
                            final command = _recentCommands[commandIndex];
                            return ListTile(
                              dense: true,
                              leading: const Icon(Icons.history, size: 16),
                              title: _buildHighlightedText(
                                command,
                                _currentInput,
                              ),
                              onTap: () => _selectSuggestion(command),
                            );
                          }
                        },
                      ),
                    ),
                  )
                  .animate()
                  .fadeIn(duration: 200.ms)
                  .slideY(begin: -0.2, end: 0, duration: 200.ms),
            ),
          ),
    );
  }

  Widget _buildHighlightedText(String text, String query) {
    if (query.isEmpty) return Text(text, style: const TextStyle(fontSize: 14));

    final spans = <TextSpan>[];
    final lowText = text.toLowerCase();
    final lowQuery = query.toLowerCase();

    int start = 0;
    int index = lowText.indexOf(lowQuery);

    while (index != -1) {
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }

      spans.add(
        TextSpan(
          text: text.substring(index, index + query.length),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            backgroundColor: Theme.of(
              context,
            ).colorScheme.primary.withOpacity(0.2),
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );

      start = index + query.length;
      index = lowText.indexOf(lowQuery, start);
    }

    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }

    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 14, color: Colors.black87),
        children: spans,
      ),
    );
  }

  void _selectSuggestion(String suggestion) {
    _controller.text = suggestion;
    _hideOverlay();
    _submitCommand();
  }

  void _submitCommand() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    HapticFeedback.lightImpact();

    final provider = Provider.of<PlaygroundProvider>(context, listen: false);
    provider.processCommand(text).then((_) {
      final lastResult = provider.lastCommand;
      if (lastResult != null && !lastResult.isSuccessful) {
        _shakeController.forward().then((_) => _shakeController.reset());
      }
    });

    _controller.clear();
    _currentInput = '';
    widget.onSubmit?.call();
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
    return CompositedTransformTarget(
      link: _layerLink,
      child: Consumer<PlaygroundProvider>(
        builder: (context, provider, child) {
          return AnimatedBuilder(
            animation: _shakeAnimation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(_shakeAnimation.value, 0),
                child: Card(
                  child: Padding(
                    padding: widget.padding ?? const EdgeInsets.all(16.0),
                    child: AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale:
                              _focusNode.hasFocus ? _pulseAnimation.value : 1.0,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius:
                                  widget.borderRadius ??
                                  BorderRadius.circular(12),
                              boxShadow:
                                  _focusNode.hasFocus
                                      ? [
                                        BoxShadow(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary
                                              .withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                      : null,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _controller,
                                    focusNode: _focusNode,
                                    enabled: !provider.isProcessing,
                                    onSubmitted: (_) => _submitCommand(),
                                    decoration: InputDecoration(
                                      hintText:
                                          widget.hintText ??
                                          'Enter a command...',
                                      prefixIcon:
                                          provider.isProcessing
                                              ? const Padding(
                                                padding: EdgeInsets.all(12.0),
                                                child: SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                      ),
                                                ),
                                              )
                                              : const Icon(
                                                Icons.chat_bubble_outline,
                                              ),
                                      suffixIcon: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (widget.enableVoiceInput)
                                            IconButton(
                                              icon: const Icon(Icons.mic),
                                              onPressed: () {
                                                // Voice input implementation would go here
                                              },
                                            ),
                                          if (_controller.text.isNotEmpty)
                                            IconButton(
                                              icon: const Icon(Icons.clear),
                                              onPressed: () {
                                                _controller.clear();
                                                _hideOverlay();
                                              },
                                            ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.help_outline,
                                            ),
                                            onPressed: _showHelp,
                                          ),
                                        ],
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            widget.borderRadius ??
                                            BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.grey.withOpacity(0.3),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            widget.borderRadius ??
                                            BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color:
                                              Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed:
                                      provider.isProcessing
                                          ? null
                                          : _submitCommand,
                                  child:
                                      provider.isProcessing
                                          ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                          : const Text('Send'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Compact version for tight spaces
class CompactCommandInput extends StatefulWidget {
  final ValueChanged<String>? onSubmit;
  final String? hintText;

  const CompactCommandInput({super.key, this.onSubmit, this.hintText});

  @override
  State<CompactCommandInput> createState() => _CompactCommandInputState();
}

class _CompactCommandInputState extends State<CompactCommandInput> {
  final TextEditingController _controller = TextEditingController();

  void _submit() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.onSubmit?.call(text);
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: widget.hintText ?? 'Quick command...',
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _submit,
            iconSize: 20,
          ),
        ],
      ),
    );
  }
}

// Voice-focused input
class VoiceCommandInput extends StatefulWidget {
  final ValueChanged<String>? onCommand;
  final bool isListening;

  const VoiceCommandInput({
    super.key,
    this.onCommand,
    this.isListening = false,
  });

  @override
  State<VoiceCommandInput> createState() => _VoiceCommandInputState();
}

class _VoiceCommandInputState extends State<VoiceCommandInput>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(VoiceCommandInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isListening && !oldWidget.isListening) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isListening && oldWidget.isListening) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isListening ? _pulseAnimation.value : 1.0,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  widget.isListening
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade300,
              boxShadow:
                  widget.isListening
                      ? [
                        BoxShadow(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ]
                      : null,
            ),
            child: Icon(
              Icons.mic,
              size: 32,
              color: widget.isListening ? Colors.white : Colors.grey.shade600,
            ),
          ),
        );
      },
    );
  }
}
