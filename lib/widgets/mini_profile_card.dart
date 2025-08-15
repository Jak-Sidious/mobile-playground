import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playground_provider.dart';

class MiniProfileCard extends StatelessWidget {
  final double scale;
  final bool showName;
  const MiniProfileCard({super.key, this.scale = 0.7, this.showName = true});
  @override
  Widget build(BuildContext context) {
    return Consumer<PlaygroundProvider>(
      builder: (context, provider, child) {
        final config = provider.config;
        return Transform.scale(
          scale: scale,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: config.backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: config.textColor.withOpacity(0.2)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: config.textColor.withOpacity(0.1),
                  ),
                  child: Icon(
                    Icons.account_circle,
                    size: 24,
                    color: config.textColor.withOpacity(0.7),
                  ),
                ),
                if (showName) ...[
                  const SizedBox(height: 8),
                  Text(
                    config.displayName,
                    style: TextStyle(
                      fontSize: config.textSize * 0.4,
                      color: config.textColor,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
