import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/playground_provider.dart';
import 'animated_background.dart';

class PlaygroundDisplay extends StatelessWidget {
  const PlaygroundDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaygroundProvider>(
      builder: (context, provider, child) {
        final config = provider.config;

        return Card(
          child: AnimatedBackground(
            enableGradientAnimation: true,
            enableParticleAnimation: false,
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300, width: 2),
              ),
              child: Column(
                mainAxisAlignment: config.mainAxisAlignment,
                children: [
                  Container(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          config.displayName,
                          style: TextStyle(
                            fontSize: config.textSize,
                            fontWeight: FontWeight.bold,
                            color: config.textColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1.0, 1.0),
                        duration: 300.ms,
                      ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
