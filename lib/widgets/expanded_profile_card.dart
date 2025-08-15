import 'package:flutter/material.dart';
import 'package:mobile_playground/widgets/customizable_profile_card.dart';
import 'package:provider/provider.dart';
import '../providers/playground_provider.dart';

class ExpandedProfileCard extends StatefulWidget {
  final bool isCollapsible;
  const ExpandedProfileCard({super.key, this.isCollapsible = true});
  @override
  State<ExpandedProfileCard> createState() => _ExpandedProfileCardState();
}

class _ExpandedProfileCardState extends State<ExpandedProfileCard> {
  bool _isExpanded = true;
  @override
  Widget build(BuildContext context) {
    return Consumer<PlaygroundProvider>(
      builder: (context, provider, child) {
        final config = provider.config;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          child: Column(
            children: [
              if (widget.isCollapsible)
                GestureDetector(
                  onTap: () => setState(() => _isExpanded = !_isExpanded),
                  child: Row(
                    children: [
                      Icon(
                        _isExpanded ? Icons.expand_less : Icons.expand_more,
                        color: config.textColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Profile Card',
                        style: TextStyle(
                          fontSize: config.textSize * 0.6,
                          fontWeight: FontWeight.bold,
                          color: config.textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              if (_isExpanded) ...[
                const SizedBox(height: 16),
                const CustomizableProfileCard(),
              ],
            ],
          ),
        );
      },
    );
  }
}
