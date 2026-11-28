import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// One soft glowing circle. Add or remove orbs to change the look.
@immutable
class GlowOrb {
  const GlowOrb({
    required this.alignment,
    required this.color,
    this.radius = 0.8,
    this.drift = const Offset(0.08, 0.06),
    this.phase = 0,
  });

  /// Resting position inside the screen.
  final Alignment alignment;
  final Color color;

  /// Radius as a fraction of the screen width.
  final double radius;

  /// How far the orb wanders, as a fraction of the screen size.
  final Offset drift;

  /// Offsets the animation (0 to 1) so orbs don't move in sync.
  final double phase;
}

/// Dark base + drifting [GlowOrb]s + film grain, with [child] on top.
class GrainyBackground extends StatefulWidget {
  const GrainyBackground({
    super.key,
    required this.orbs,
    required this.child,
    this.baseColor = const Color(0xFF0B0B0B),
    this.grainOpacity = 0.07,
    this.driftDuration = const Duration(seconds: 24),
  });

  final List<GlowOrb> orbs;
  final Widget child;
  final Color baseColor;
  final double grainOpacity;
  final Duration driftDuration;

  @override
  State<GrainyBackground> createState() => _GrainyBackgroundState();
}

class _GrainyBackgroundState extends State<GrainyBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.driftDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the system "reduce motion" setting.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: widget.baseColor),
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (_, _) => CustomPaint(
              painter: _OrbPainter(orbs: widget.orbs, t: _controller.value),
            ),
          ),
        ),
        // Static, so the boundary makes it paint only once per size.
        RepaintBoundary(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _GrainPainter(opacity: widget.grainOpacity),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _OrbPainter extends CustomPainter {
  const _OrbPainter({required this.orbs, required this.t});

  final List<GlowOrb> orbs;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (final orb in orbs) {
      final angle = 2 * math.pi * (t + orb.phase);
      final shift = Offset(
        math.sin(angle) * orb.drift.dx * size.width,
        math.cos(angle) * orb.drift.dy * size.height,
      );
      final center = orb.alignment.alongSize(size) + shift;
      final rect = Rect.fromCircle(
        center: center,
        radius: size.width * orb.radius,
      );

      final paint = Paint()
        ..shader = RadialGradient(
          colors: [orb.color, orb.color.withValues(alpha: 0)],
        ).createShader(rect);
      canvas.drawCircle(center, rect.width / 2, paint);
    }
  }

  @override
  bool shouldRepaint(_OrbPainter old) => old.t != t || old.orbs != orbs;
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter({required this.opacity});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    // Fixed seed: the grain is identical on every paint.
    final random = math.Random(42);
    final count = (size.width * size.height / 30).round();
    final light = <Offset>[];
    final dark = <Offset>[];

    for (var i = 0; i < count; i++) {
      final point = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      (i.isEven ? light : dark).add(point);
    }

    Paint dots(Color color) => Paint()
      ..color = color.withValues(alpha: opacity)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    canvas.drawPoints(ui.PointMode.points, light, dots(Colors.white));
    canvas.drawPoints(ui.PointMode.points, dark, dots(Colors.black));
  }

  @override
  bool shouldRepaint(_GrainPainter old) => old.opacity != opacity;
}
