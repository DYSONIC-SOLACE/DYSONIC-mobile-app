import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../data/status/system_status.dart';
import '../../../theme/app_brand.dart';
import '../../../theme/app_motion.dart';
import '../status_presentation.dart';

const _water = [AppBrand.waterLight, AppBrand.waterDeep];
const _salt = [AppBrand.saltLight, AppBrand.saltDeep];

/// Where the drain limit sits inside the salt half of the heating chamber.
const _limitAt = 0.85;

/// A live picture of the system: source, heating, then the two outputs.
class SystemDiagram extends StatefulWidget {
  const SystemDiagram({super.key, required this.status});

  final SystemStatus status;

  @override
  State<SystemDiagram> createState() => _SystemDiagramState();
}

class _SystemDiagramState extends State<SystemDiagram>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.stop();
    } else if (!_motion.isAnimating) {
      _motion.repeat();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final source = widget.status.sourceTank;
    final heating = widget.status.heatingTank;
    final tray = widget.status.dryingTray;
    final desalinated = widget.status.desalinatedWater;
    final collecting =
        widget.status.cleanWater == CleanWaterState.collecting;

    final border = theme.colorScheme.mutedForeground;
    final conditionColor = heating.condition.tone.resolve(theme);
    final saltRatio = heating.saltDrainLimitPpm <= 0
        ? 0.0
        : heating.saltPpm / heating.saltDrainLimitPpm;

    Widget liquid(double level, List<Color> colors, {Color? limit}) =>
        _Liquid(level: level, colors: colors, motion: _motion, limit: limit);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            children: [
              FractionallySizedBox(
                widthFactor: 0.6,
                child: _Vessel(
                  height: 84,
                  border: border,
                  liquid: liquid(source.water.fraction, _water),
                  child: Center(
                    child: _Tag(
                      number: 1,
                      title: 'Source water',
                      value: '${source.water.percent}%',
                    ),
                  ),
                ),
              ),
              _Pipe(
                open: source.refillValve == ValveState.open,
                color: AppBrand.waterLight,
                motion: _motion,
              ),
              FractionallySizedBox(
                widthFactor: 0.9,
                child: _Vessel(
                  height: 132,
                  border: heating.condition == TankCondition.normal
                      ? border
                      : conditionColor,
                  liquid: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: liquid(heating.water.fraction, _water)),
                      Container(width: 2, color: border),
                      Expanded(
                        child: liquid(
                          saltRatio * _limitAt,
                          _salt,
                          limit: theme.colorScheme.destructive,
                        ),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _Tag(
                          number: 2,
                          title: 'Heating chamber',
                          value: heating.condition.label,
                          valueColor: conditionColor,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Center(
                                child: _Tag(
                                  title: 'Water',
                                  value: '${heating.water.percent}%',
                                ),
                              ),
                            ),
                            Expanded(
                              child: Center(
                                child: _Tag(
                                  title: 'Salt',
                                  value: '${(saltRatio * 100).round()}%',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _Pipe(
                      open: heating.drainValve == ValveState.open,
                      color: AppBrand.saltLight,
                      motion: _motion,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Pipe(
                      open: collecting,
                      color: AppBrand.waterLight,
                      motion: _motion,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _Vessel(
                      height: 92,
                      border: border,
                      // The backend sends no tray level, so the phase
                      // stands in for it.
                      liquid: liquid(switch (tray.phase) {
                        DryingPhase.idle => 0,
                        DryingPhase.drying => 0.35,
                        DryingPhase.done => 0.7,
                      }, _salt),
                      child: Center(
                        child: _Tag(
                          number: 3,
                          title: 'Salt drying',
                          value: tray.phase.label,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Vessel(
                      height: 92,
                      border: border,
                      liquid: liquid(desalinated.fraction, _water),
                      child: Center(
                        child: _Tag(
                          number: 4,
                          title: 'Desalinated',
                          value: '${desalinated.percent}%',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An outlined tank: [liquid] behind, [child] on top.
class _Vessel extends StatelessWidget {
  const _Vessel({
    required this.height,
    required this.border,
    required this.liquid,
    required this.child,
  });

  final double height;
  final Color border;
  final Widget liquid;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: ShadTheme.of(context).colorScheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 2.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13.5),
        child: Stack(fit: StackFit.expand, children: [liquid, child]),
      ),
    );
  }
}

/// A readable label over the liquid.
class _Tag extends StatelessWidget {
  const _Tag({
    required this.title,
    required this.value,
    this.number,
    this.valueColor,
  });

  final String title;
  final String value;
  final int? number;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final text = theme.textTheme.small;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.card.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(10),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              number == null ? title : '$number · $title',
              style: text.copyWith(fontSize: 12),
            ),
            Text(
              value,
              style: text.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Liquid that glides to [level] and has a moving surface.
class _Liquid extends StatelessWidget {
  const _Liquid({
    required this.level,
    required this.colors,
    required this.motion,
    this.limit,
  });

  final double level;
  final List<Color> colors;
  final Animation<double> motion;

  /// If set, draws the drain limit line in this color.
  final Color? limit;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: level.clamp(0.0, 1.0)),
      duration: AppMotion.slow * 2,
      curve: AppMotion.emphasized,
      builder: (context, value, _) => CustomPaint(
        size: Size.infinite,
        painter: _LiquidPainter(value, colors, motion, limit),
      ),
    );
  }
}

class _LiquidPainter extends CustomPainter {
  _LiquidPainter(this.level, this.colors, this.motion, this.limit)
    : super(repaint: motion);

  final double level;
  final List<Color> colors;
  final Animation<double> motion;
  final Color? limit;

  @override
  void paint(Canvas canvas, Size size) {
    if (level > 0) {
      final top = size.height * (1 - level);
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width + 4; x += 4) {
        final wave = math.sin((x / 40 + motion.value) * 2 * math.pi) * 2;
        path.lineTo(x, top + wave);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ).createShader(Rect.fromLTRB(0, top, size.width, size.height)),
      );
    }

    final limitColor = limit;
    if (limitColor == null) return;

    final y = size.height * (1 - _limitAt);
    final paint = Paint()
      ..color = limitColor
      ..strokeWidth = 1.5;
    for (var x = 4.0; x < size.width - 4; x += 10) {
      canvas.drawLine(Offset(x, y), Offset(x + 5, y), paint);
    }
  }

  @override
  bool shouldRepaint(_LiquidPainter old) =>
      old.level != level || old.colors != colors || old.limit != limit;
}

/// A short vertical pipe. Dashes move while it is open.
class _Pipe extends StatelessWidget {
  const _Pipe({
    required this.open,
    required this.color,
    required this.motion,
  });

  final bool open;
  final Color color;
  final Animation<double> motion;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;

    return Center(
      child: Container(
        width: 14,
        height: 24,
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: open ? color : scheme.card,
          border: Border.symmetric(
            vertical: BorderSide(color: scheme.mutedForeground, width: 2.5),
          ),
        ),
        child: open
            ? CustomPaint(painter: _FlowPainter(motion, scheme.card))
            : null,
      ),
    );
  }
}

class _FlowPainter extends CustomPainter {
  _FlowPainter(this.motion, this.color) : super(repaint: motion);

  final Animation<double> motion;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final x = size.width / 2;
    for (var y = motion.value * 10 - 10; y < size.height; y += 10) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 4), paint);
    }
  }

  @override
  bool shouldRepaint(_FlowPainter old) => old.color != color;
}