import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/playground_provider.dart';
import '../models/ui_configuration.dart';

class CustomizableProfileCard extends StatelessWidget {
  final String? avatarUrl;
  final IconData? avatarIcon;
  final bool showStats;
  final bool showQuickActions;
  final EdgeInsets? padding;
  final double? width;
  final double? height;

  const CustomizableProfileCard({
    super.key,
    this.avatarUrl,
    this.avatarIcon,
    this.showStats = true,
    this.showQuickActions = true,
    this.padding,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaygroundProvider>(
      builder: (context, provider, child) {
        final config = provider.config;
        final stats = provider.statistics;
        return Container(
              width: width,
              height: height,
              padding: padding ?? const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: config.backgroundColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: config.textColor.withOpacity(0.2),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: config.backgroundColor.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildAvatar(config),
                  const SizedBox(height: 16),
                  _buildDisplayName(config),
                  const SizedBox(height: 8),
                  _buildPositionIndicator(config),
                  if (showStats) ...[
                    const SizedBox(height: 20),
                    _buildStatsSection(config, stats),
                  ],
                  if (showQuickActions) ...[
                    const SizedBox(height: 20),
                    _buildQuickActions(context, provider, config),
                  ],
                ],
              ),
            )
            .animate()
            .fadeIn(duration: 500.ms)
            .slideY(begin: 0.3, end: 0, duration: 500.ms)
            .then(delay: 200.ms)
            .shimmer(
              duration: 2000.ms,
              color: config.textColor.withOpacity(0.1),
            );
      },
    );
  }

  Widget _buildAvatar(UIConfiguration config) {
    if (avatarUrl != null) {
      return Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: config.textColor.withOpacity(0.1),
              border: Border.all(
                color: config.textColor.withOpacity(0.3),
                width: 3,
              ),
            ),
            child: ClipOval(
              child: Image.network(
                avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildIconAvatar(config);
                },
              ),
            ),
          )
          .animate()
          .scale(duration: 300.ms)
          .then()
          .shimmer(duration: 1500.ms, color: config.textColor.withOpacity(0.3));
    } else {
      return _buildIconAvatar(config);
    }
  }

  Widget _buildIconAvatar(UIConfiguration config) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: config.textColor.withOpacity(0.1),
        border: Border.all(color: config.textColor.withOpacity(0.3), width: 3),
      ),
      child: Icon(
        avatarIcon ?? Icons.person,
        size: 40,
        color: config.textColor.withOpacity(0.7),
      ),
    );
  }

  Widget _buildDisplayName(UIConfiguration config) {
    return Text(
      config.displayName,
      style: TextStyle(
        fontSize: config.textSize * 0.8,
        fontWeight: FontWeight.bold,
        color: config.textColor,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildPositionIndicator(UIConfiguration config) {
    return Text(
      _getPositionDisplayText(config.position),
      style: TextStyle(
        fontSize: config.textSize * 0.6,
        color: config.textColor.withOpacity(0.7),
        fontStyle: FontStyle.italic,
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 300.ms);
  }

  Widget _buildStatsSection(UIConfiguration config, Map<String, int> stats) {
    return Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: config.textColor.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: config.textColor.withOpacity(0.1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                config,
                Icons.flash_on,
                stats['totalCommands'].toString(),
                'Commands',
              ),
              _buildDivider(config),
              _buildStatItem(
                config,
                Icons.check_circle,
                '${(stats['successfulCommands']! / (stats['totalCommands']! == 0 ? 1 : stats['totalCommands']!) * 100).round()}%',
                'Success',
              ),
              _buildDivider(config),
              _buildStatItem(
                config,
                Icons.text_fields,
                '${config.textSize.toInt()}px',
                'Size',
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 400.ms, duration: 300.ms)
        .slideX(begin: -0.2, end: 0, duration: 300.ms);
  }

  Widget _buildStatItem(
    UIConfiguration config,
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      children: [
        Icon(icon, size: 20, color: config.textColor.withOpacity(0.7)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: config.textSize * 0.5,
            fontWeight: FontWeight.bold,
            color: config.textColor,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: config.textSize * 0.4,
            color: config.textColor.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider(UIConfiguration config) {
    return Container(
      height: 40,
      width: 1,
      color: config.textColor.withOpacity(0.2),
    );
  }

  Widget _buildQuickActions(
    BuildContext context,
    PlaygroundProvider provider,
    UIConfiguration config,
  ) {
    return Column(
          children: [
            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: config.textSize * 0.6,
                fontWeight: FontWeight.bold,
                color: config.textColor,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildQuickActionButton(
                  context,
                  provider,
                  config,
                  Icons.palette,
                  'Color',
                  () => _cycleColor(provider),
                ),
                _buildQuickActionButton(
                  context,
                  provider,
                  config,
                  Icons.format_size,
                  'Size',
                  () => _cycleTextSize(provider),
                ),
                _buildQuickActionButton(
                  context,
                  provider,
                  config,
                  Icons.open_with,
                  'Position',
                  () => _cyclePosition(provider),
                ),
                _buildQuickActionButton(
                  context,
                  provider,
                  config,
                  Icons.refresh,
                  'Reset',
                  () => provider.resetConfiguration(),
                ),
              ],
            ),
          ],
        )
        .animate()
        .fadeIn(delay: 500.ms, duration: 300.ms)
        .slideY(begin: 0.3, end: 0, duration: 300.ms);
  }

  Widget _buildQuickActionButton(
    BuildContext context,
    PlaygroundProvider provider,
    UIConfiguration config,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return GestureDetector(
          onTap: onTap,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: config.textColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: config.textColor.withOpacity(0.2)),
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: config.textColor.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: config.textSize * 0.35,
                  color: config.textColor.withOpacity(0.7),
                ),
              ),
            ],
          ),
        )
        .animate()
        .scale(delay: (label.length * 50).ms, duration: 200.ms)
        .then()
        .shimmer(duration: 2000.ms, color: config.textColor.withOpacity(0.1));
  }

  void _cycleColor(PlaygroundProvider provider) {
    final colors = ['red', 'blue', 'green', 'purple', 'orange'];
    final currentIndex = colors.indexOf(
      _getCurrentColorName(provider.config.backgroundColor),
    );
    final nextIndex = (currentIndex + 1) % colors.length;
    provider.processCommand('make background ${colors[nextIndex]}');
  }

  void _cycleTextSize(PlaygroundProvider provider) {
    final sizes = ['tiny', 'small', 'medium', 'large', 'huge'];
    final currentIndex = sizes.indexOf(
      _getCurrentSizeName(provider.config.textSize),
    );
    final nextIndex = (currentIndex + 1) % sizes.length;
    provider.processCommand('make text ${sizes[nextIndex]}');
  }

  void _cyclePosition(PlaygroundProvider provider) {
    final positions = ['top', 'center', 'bottom'];
    final currentIndex = positions.indexOf(provider.config.position);
    final nextIndex = (currentIndex + 1) % positions.length;
    provider.processCommand('move to ${positions[nextIndex]}');
  }

  String _getCurrentColorName(Color color) {
    if (color == Colors.red) return 'red';
    if (color == Colors.blue) return 'blue';
    if (color == Colors.green) return 'green';
    if (color == Colors.purple) return 'purple';
    if (color == Colors.orange) return 'orange';
    return 'red'; // default
  }

  String _getCurrentSizeName(double size) {
    if (size <= 12) return 'tiny';
    if (size <= 16) return 'small';
    if (size <= 20) return 'medium';
    if (size <= 24) return 'large';
    return 'huge';
  }

  String _getPositionDisplayText(String position) {
    switch (position) {
      case 'top':
        return '↑ Top Position';
      case 'bottom':
        return '↓ Bottom Position';
      case 'center':
      default:
        return '• Center Position';
    }
  }
}
