import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/formatters.dart';
import '../../../data/dashboard/dashboard_snapshot.dart';
import '../../../theme/app_brand.dart';
import '../../../theme/app_motion.dart';
import '../dashboard_presentation.dart';

/// Point in the entrance where the ring is filled and the particles burst.
const _ringDone = 0.62;

bool _isFull(EnergyReading energy) => energy.percent.round() >= 100;

class EnergyGauge extends StatefulWidget {
  const EnergyGauge({
    super.key,
    required this.energy,
    required this.updatedAt,
    this.diameter = 230,
  });

  final EnergyReading energy;
  final DateTime updatedAt;
  final double diameter;

  @override
  State<EnergyGauge> createState() => _EnergyGaugeState();
}

class _EnergyGaugeState extends State<EnergyGauge>
    with TickerProviderStateMixin {
  static const double _badge = 44;

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: AppMotion.slow * 2.2,
  );

  /// The breathing of the full-charge glow.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  late final Animation<double> _sweep = _interval(
    0,
    _ringDone,
    AppMotion.emphasized,
  );
  late final Animation<double> _dialScale = Tween<double>(
    begin: 0.9,
    end: 1,
  ).animate(_interval(0, 0.35, Curves.easeOutBack));
  late final Animation<double> _badgeScale = _interval(
    0.3,
    _ringDone,
    Curves.easeOutBack,
  );
  late final Animation<double> _glow = _interval(0.4, _ringDone, Curves.easeIn);
  late final Animation<double> _burst = _interval(_ringDone, 1, Curves.linear);

  bool _wasVisible = false;

  Animation<double> _interval(double begin, double end, Curve curve) =>
      CurvedAnimation(
        parent: _intro,
        curve: Interval(begin, end, curve: curve),
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hidden tabs have tickers turned off, so turning back on means the
    // user has just navigated here.
    final visible = TickerMode.of(context);
    if (visible && !_wasVisible) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _intro.value = 1;
      } else {
        _intro.forward(from: 0);
      }
    }
    _wasVisible = visible;
    _syncPulse();
  }

  @override
  void didUpdateWidget(EnergyGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Celebrate when a live update reaches full charge.
    if (_isFull(widget.energy) &&
        !_isFull(oldWidget.energy) &&
        !MediaQuery.disableAnimationsOf(context)) {
      _intro.forward(from: _ringDone);
    }
    _syncPulse();
  }

  void _syncPulse() {
    if (_isFull(widget.energy) && !MediaQuery.disableAnimationsOf(context)) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final energy = widget.energy;
    final diameter = widget.diameter;
    final inner = diameter * 0.74;

    return Semantics(
      label:
          'Energy usage ${energy.percent.round()} percent, '
          '${Formatters.decimal(energy.volts)} volts, ${energy.state.label}',
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox.square(
            dimension: diameter,
            // Animates between live updates.
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: energy.fraction,
                end: energy.fraction,
              ),
              duration: AppMotion.slow,
              curve: AppMotion.emphasized,
              // Animates the entrance on each visit.
              builder: (context, target, _) => AnimatedBuilder(
                animation: _intro,
                builder: (context, _) {
                  final progress = target * _sweep.value;

                  return Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      if (_isFull(energy))
                        CustomPaint(
                          size: Size.square(diameter),
                          painter: _FullChargePainter(
                            glow: _glow,
                            pulse: _pulse,
                            burst: _burst,
                          ),
                        ),
                      CustomPaint(
                        size: Size.square(diameter),
                        painter: _GaugePainter(
                          progress: progress,
                          trackColor: AppBrand.yellow.withValues(alpha: 0.25),
                        ),
                      ),
                      ScaleTransition(
                        scale: _dialScale,
                        child: _InnerDial(
                          diameter: inner,
                          percent: (progress * 100).round(),
                          volts: energy.volts,
                        ),
                      ),
                      // Sits in the opening at the bottom of the ring.
                      Positioned(
                        bottom: (diameter - inner) / 2 - _badge / 2,
                        child: ScaleTransition(
                          scale: _badgeScale,
                          child: _BoltBadge(
                            size: _badge,
                            charging: energy.state == EnergyState.charging,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          FadeTransition(
            opacity: _sweep,
            child: _GaugeCaption(
              state: energy.state,
              updatedAt: widget.updatedAt,
            ),
          ),
        ],
      ),
    );
  }
}

/// Glow behind the ring plus a one-time burst of particles.
class _FullChargePainter extends CustomPainter {
  _FullChargePainter({
    required this.glow,
    required this.pulse,
    required this.burst,
  }) : super(repaint: Listenable.merge([glow, pulse, burst]));

  final Animation<double> glow;
  final Animation<double> pulse;
  final Animation<double> burst;

  static const _particles = 40;

  /// Spreads the particles evenly without looking like a grid.
  static const _goldenAngle = 2.39996;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * 0.47;

    final strength = glow.value * (0.45 + 0.55 * pulse.value);
    if (strength > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        _GaugePainter._startAngle,
        _GaugePainter._sweepAngle,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = size.width * (0.08 + 0.05 * pulse.value)
          ..color = AppBrand.energyStart.withValues(alpha: 0.7 * strength)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
      );
    }

    final t = burst.value;
    if (t <= 0 || t >= 1) return;

    final eased = Curves.easeOutCubic.transform(t);
    for (var i = 0; i < _particles; i++) {
      final angle = i * _goldenAngle;
      final travel = 18 + (i * 37 % 41);
      final color = i.isEven ? AppBrand.energyStart : AppBrand.energyEnd;

      canvas.drawCircle(
        center + Offset.fromDirection(angle, radius + travel * eased),
        (2 + i % 3) * (1 - t * 0.5),
        Paint()..color = color.withValues(alpha: 1 - t),
      );
    }
  }

  @override
  bool shouldRepaint(_FullChargePainter old) => false;
}

class _InnerDial extends StatelessWidget {
  const _InnerDial({
    required this.diameter,
    required this.percent,
    required this.volts,
  });

  final double diameter;
  final int percent;
  final double volts;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    // Dark ink instead of white: white on the yellow end has too little contrast.
    const ink = AppBrand.ink;

    return Container(
      width: diameter,
      height: diameter,
      padding: const EdgeInsets.only(bottom: 20),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppBrand.energyStart, AppBrand.energyEnd],
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Energy usage',
              style: theme.textTheme.small.copyWith(
                color: ink.withValues(alpha: 0.75),
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '$percent%',
              style: theme.textTheme.h1Large.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            Text(
              '${Formatters.decimal(volts)} V',
              style: theme.textTheme.large.copyWith(
                color: ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoltBadge extends StatelessWidget {
  const _BoltBadge({required this.size, required this.charging});

  final double size;
  final bool charging;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
      child: Icon(
        charging ? LucideIcons.zap : LucideIcons.zapOff,
        size: 22,
        color: AppBrand.energyEnd,
      ),
    );
  }
}

class _GaugeCaption extends StatelessWidget {
  const _GaugeCaption({required this.state, required this.updatedAt});

  final EnergyState state;
  final DateTime updatedAt;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: state.tone.resolve(theme),
          ),
          child: const SizedBox.square(dimension: 8),
        ),
        const SizedBox(width: 8),
        Text(
          '${state.label} · Updated ${Formatters.clock(updatedAt)}',
          style: theme.textTheme.small.copyWith(
            color: theme.colorScheme.mutedForeground,
          ),
        ),
      ],
    );
  }
}

/// A 270° ring with a gap at the bottom.
class _GaugePainter extends CustomPainter {
  const _GaugePainter({required this.progress, required this.trackColor});

  final double progress;
  final Color trackColor;

  static const _startAngle = 3 * math.pi / 4;
  static const _sweepAngle = 3 * math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.06;
    final rect = (Offset.zero & size).deflate(stroke / 2);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = trackColor;
    canvas.drawArc(rect, _startAngle, _sweepAngle, false, track);

    if (progress <= 0) return;

    // The angle a round cap adds, so the gradient covers both ends.
    final cap = stroke / rect.width;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: _sweepAngle + 2 * cap,
        colors: const [AppBrand.energyStart, AppBrand.energyEnd],
        transform: GradientRotation(_startAngle - cap),
      ).createShader(rect);
    canvas.drawArc(rect, _startAngle, _sweepAngle * progress, false, arc);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.progress != progress || old.trackColor != trackColor;
}
