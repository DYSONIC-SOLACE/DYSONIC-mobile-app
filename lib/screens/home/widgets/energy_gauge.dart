import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/formatters.dart';
import '../../../data/dashboard/dashboard_snapshot.dart';
import '../../../theme/app_brand.dart';
import '../../../theme/app_motion.dart';
import '../dashboard_presentation.dart';

class EnergyGauge extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final inner = diameter * 0.74;
    const badge = 44.0;

    return Semantics(
      label:
          'Energy usage ${energy.percent.round()} percent, '
          '${Formatters.decimal(energy.volts)} volts, ${energy.state.label}',
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox.square(
            dimension: diameter,
            child: TweenAnimationBuilder<double>(
              // Starts at 0 on first build, then animates between updates.
              tween: Tween<double>(begin: 0, end: energy.fraction),
              duration: AppMotion.slow,
              curve: AppMotion.emphasized,
              builder: (context, progress, _) => Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size.square(diameter),
                    painter: _GaugePainter(
                      progress: progress,
                      trackColor: AppBrand.yellow.withValues(alpha: 0.25),
                    ),
                  ),
                  _InnerDial(
                    diameter: inner,
                    percent: (progress * 100).round(),
                    volts: energy.volts,
                  ),
                  // Sits in the opening at the bottom of the ring.
                  Positioned(
                    bottom: (diameter - inner) / 2 - badge / 2,
                    child: _BoltBadge(
                      size: badge,
                      charging: energy.state == EnergyState.charging,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          _GaugeCaption(state: energy.state, updatedAt: updatedAt),
        ],
      ),
    );
  }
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

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        startAngle: 0,
        endAngle: _sweepAngle,
        colors: [AppBrand.energyStart, AppBrand.energyEnd],
        transform: GradientRotation(_startAngle),
      ).createShader(rect);
    canvas.drawArc(rect, _startAngle, _sweepAngle * progress, false, arc);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.progress != progress || old.trackColor != trackColor;
}
