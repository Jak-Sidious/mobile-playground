import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playground_provider.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  final Duration animationDuration;
  final bool enableGradientAnimation;
  final bool enableParticleAnimation;

  const AnimatedBackground({
    super.key,
    required this.child,
    this.animationDuration = const Duration(seconds: 3),
    this.enableGradientAnimation = true,
    this.enableParticleAnimation = false,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _gradientController;
  late AnimationController _particleController;
  late Animation<double> _gradientAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _gradientController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _particleController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );

    _gradientAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _gradientController, curve: Curves.easeInOut),
    );

    if (widget.enableGradientAnimation) {
      _gradientController.repeat(reverse: true);
    }

    if (widget.enableParticleAnimation) {
      _particleController.repeat();
    }
  }

  @override
  void dispose() {
    _gradientController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaygroundProvider>(
      builder: (context, provider, child) {
        final backgroundColor = provider.config.backgroundColor;

        return Stack(
          children: [
            if (widget.enableGradientAnimation)
              _buildGradientBackground(backgroundColor)
            else
              Container(color: backgroundColor),

            if (widget.enableParticleAnimation)
              _buildParticleAnimation(backgroundColor),

            widget.child,
          ],
        );
      },
    );
  }

  Widget _buildGradientBackground(Color baseColor) {
    return AnimatedBuilder(
      animation: _gradientAnimation,
      builder: (context, child) {
        final t = _gradientAnimation.value;

        // Generate complementary colors
        final hsl = HSLColor.fromColor(baseColor);
        final color1 = baseColor;
        final color2 =
            hsl.withLightness((hsl.lightness + 0.1).clamp(0.0, 1.0)).toColor();
        final color3 =
            hsl.withLightness((hsl.lightness - 0.1).clamp(0.0, 1.0)).toColor();

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(color1, color2, t) ?? color1,
                Color.lerp(color2, color3, t) ?? color2,
                Color.lerp(color3, color1, t) ?? color3,
              ],
              stops: [
                (0.0 + t * 0.3).clamp(0.0, 1.0),
                (0.5 + t * 0.2).clamp(0.0, 1.0),
                (1.0 - t * 0.1).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildParticleAnimation(Color backgroundColor) {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          painter: ParticlePainter(
            animation: _particleController,
            backgroundColor: backgroundColor,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class ParticlePainter extends CustomPainter {
  final Animation<double> animation;
  final Color backgroundColor;
  final List<Particle> particles;

  ParticlePainter({required this.animation, required this.backgroundColor})
    : particles = List.generate(20, (index) => Particle(index));

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < particles.length; i++) {
      final particle = particles[i];
      final progress = (animation.value + particle.offset) % 1.0;

      final x =
          particle.startX * size.width +
          (particle.endX - particle.startX) * size.width * progress;
      final y =
          particle.startY * size.height +
          (particle.endY - particle.startY) * size.height * progress;

      paint.color =
          backgroundColor.computeLuminance() > 0.5
              ? Colors.black.withOpacity(0.1)
              : Colors.white.withOpacity(0.1);

      canvas.drawCircle(Offset(x, y), particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(ParticlePainter oldDelegate) => true;
}

class Particle {
  final double startX;
  final double startY;
  final double endX;
  final double endY;
  final double size;
  final double offset;

  Particle(int index)
    : startX = (index * 0.1) % 1.0,
      startY = (index * 0.07) % 1.0,
      endX = ((index * 0.1) + 0.3) % 1.0,
      endY = ((index * 0.07) + 0.4) % 1.0,
      size = 2.0 + (index % 5),
      offset = (index * 0.05) % 1.0;
}

// Simple animated background transition
class AnimatedBackgroundTransition extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final Duration duration;

  const AnimatedBackgroundTransition({
    super.key,
    required this.child,
    required this.backgroundColor,
    this.duration = const Duration(milliseconds: 500),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: duration,
      color: backgroundColor,
      child: child,
    );
  }
}

// Pulse background effect
class PulseBackground extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final Duration pulseDuration;
  final double pulseIntensity;

  const PulseBackground({
    super.key,
    required this.child,
    required this.baseColor,
    this.pulseDuration = const Duration(seconds: 2),
    this.pulseIntensity = 0.1,
  });

  @override
  State<PulseBackground> createState() => _PulseBackgroundState();
}

class _PulseBackgroundState extends State<PulseBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.pulseDuration,
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final hsl = HSLColor.fromColor(widget.baseColor);
        final lightness =
            hsl.lightness + (widget.pulseIntensity * _animation.value);
        final pulseColor =
            hsl.withLightness(lightness.clamp(0.0, 1.0)).toColor();

        return Container(color: pulseColor, child: widget.child);
      },
    );
  }
}

// Ripple effect background
class RippleBackground extends StatefulWidget {
  final Widget child;
  final Color backgroundColor;

  const RippleBackground({
    super.key,
    required this.child,
    required this.backgroundColor,
  });

  @override
  State<RippleBackground> createState() => _RippleBackgroundState();
}

class _RippleBackgroundState extends State<RippleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _showRipple = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void triggerRipple() {
    setState(() {
      _showRipple = true;
    });
    _controller.forward().then((_) {
      _controller.reset();
      setState(() {
        _showRipple = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: widget.backgroundColor),
        if (_showRipple)
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3 * (1 - _animation.value)),
                ),
              );
            },
          ),
        widget.child,
      ],
    );
  }
}
