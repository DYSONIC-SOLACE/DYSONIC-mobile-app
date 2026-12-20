import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../data/status/system_status.dart';
import '../../../theme/app_brand.dart';
import '../../../theme/app_motion.dart';
import '../status_presentation.dart';

/// A live picture of the system, top to bottom: tanks that fill to their
/// real levels, pipes that light up when a valve is open, and numbered
/// badges that match the cards below.
class SystemDiagram extends StatelessWidget {
  const SystemDiagram({super.key, required this.status});

  final SystemStatus status;

  /// Widest the diagram gets. Lower it to make the diagram smaller.
  static const double _maxWidth = 170;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final heating = status.heatingTank;

    final heatingOutline = heating.condition == TankCondition.normal
        ? colors.mutedForeground
        : heating.condition.tone.resolve(theme);

    return Semantics(
      label: _describe(status),
      excludeSemantics: true,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: AspectRatio(
            aspectRatio: _DiagramPainter.width / _DiagramPainter.height,
            child: TweenAnimationBuilder<_Levels>(
              // Starts empty on first build, then glides between updates.
              tween: _LevelsTween(
                begin: const _Levels(),
                end: _Levels.of(status),
              ),
              duration: AppMotion.slow * 2,
              curve: AppMotion.emphasized,
              builder: (context, levels, _) => CustomPaint(
                size: Size.infinite,
                painter: _DiagramPainter(
                  levels: levels,
                  refillOpen: status.sourceTank.refillValve == ValveState.open,
                  drainOpen: heating.drainValve == ValveState.open,
                  collecting: status.cleanWater == CleanWaterState.collecting,
                  showSteam: heating.water.fraction > 0,
                  outline: colors.mutedForeground,
                  heatingOutline: heatingOutline,
                  surface: colors.card,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _describe(SystemStatus s) {
    String valve(ValveState v) => v == ValveState.open ? 'open' : 'closed';

    return 'System diagram. '
        'Source water tank ${s.sourceTank.water.percent} percent full, '
        'refill valve ${valve(s.sourceTank.refillValve)}. '
        'Heating tank ${s.heatingTank.water.percent} percent full, '
        'salt at ${(s.heatingTank.saltFraction * 100).round()} percent of '
        'the drain limit, drain valve ${valve(s.heatingTank.drainValve)}. '
        'Salt drying tray ${s.dryingTray.phase.label}. '
        'Clean water ${s.cleanWater.label}.';
  }
}

/// How full each vessel is, 0.0 to 1.0. Animated as one value.
@immutable
class _Levels {
  const _Levels({
    this.source = 0,
    this.heating = 0,
    this.salt = 0,
    this.tray = 0,
    this.clean = 0,
  });

  factory _Levels.of(SystemStatus status) => _Levels(
    source: status.sourceTank.water.fraction,
    heating: status.heatingTank.water.fraction,
    salt: status.heatingTank.saltFraction,
    // The backend sends no tray or clean-water level, so the phase and
    // state stand in for them.
    tray: switch (status.dryingTray.phase) {
      DryingPhase.idle => 0,
      DryingPhase.drying => 0.45,
      DryingPhase.done => 0.85,
    },
    clean: switch (status.cleanWater) {
      CleanWaterState.idle => 0,
      CleanWaterState.collecting => 0.5,
    },
  );

  final double source;
  final double heating;
  final double salt;
  final double tray;
  final double clean;

  static _Levels lerp(_Levels a, _Levels b, double t) => _Levels(
    source: lerpDouble(a.source, b.source, t)!,
    heating: lerpDouble(a.heating, b.heating, t)!,
    salt: lerpDouble(a.salt, b.salt, t)!,
    tray: lerpDouble(a.tray, b.tray, t)!,
    clean: lerpDouble(a.clean, b.clean, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is _Levels &&
      other.source == source &&
      other.heating == heating &&
      other.salt == salt &&
      other.tray == tray &&
      other.clean == clean;

  @override
  int get hashCode => Object.hash(source, heating, salt, tray, clean);
}

class _LevelsTween extends Tween<_Levels> {
  _LevelsTween({super.begin, super.end});

  @override
  _Levels lerp(double t) => _Levels.lerp(begin!, end!, t);
}

// Shapes, in a fixed design space (186 x 280). They are getters, not
// top-level finals, so a hot reload picks up edits to them.
RRect _r(double l, double t, double r, double b, double radius) =>
    RRect.fromLTRBR(l, t, r, b, Radius.circular(radius));

Path _pathOf(List<RRect> shapes) {
  final path = Path();
  for (final shape in shapes) {
    path.addRRect(shape);
  }
  return path;
}

/// A polygon whose corners are softened with curves of the given [radius].
Path _roundedPolygon(List<Offset> points, double radius) {
  final path = Path();
  for (var i = 0; i < points.length; i++) {
    final previous = points[(i - 1 + points.length) % points.length];
    final current = points[i];
    final next = points[(i + 1) % points.length];

    final toPrevious = previous - current;
    final toNext = next - current;
    final start = current + toPrevious / toPrevious.distance * radius;
    final end = current + toNext / toNext.distance * radius;

    if (i == 0) {
      path.moveTo(start.dx, start.dy);
    } else {
      path.lineTo(start.dx, start.dy);
    }
    path.quadraticBezierTo(current.dx, current.dy, end.dx, end.dy);
  }
  return path..close();
}

typedef _PipeShape = ({RRect body, List<RRect> collars});

// 1. Source tank.
Path get _sourceBody => _pathOf([_r(53, 14, 131, 80, 10)]);
Path get _sourceParts => _pathOf([_r(81, 8, 104, 16, 3)]);

// 2. Heating tank: cut top-left corner, a nozzle on each side.
Path get _heatingBody => _roundedPolygon(const [
  Offset(33, 152),
  Offset(60, 127),
  Offset(152, 127),
  Offset(152, 194),
  Offset(33, 194),
], 8);
Path get _heatingParts =>
    _pathOf([_r(24, 164, 34, 183, 4), _r(151, 164, 161, 183, 4)]);

// 3. Drying tray.
Path get _trayBody => _pathOf([_r(8, 239, 128, 270, 8)]);

// Clean water container.
Path get _cleanBody => _pathOf([_r(137, 236, 177, 275, 8)]);
Path get _cleanParts => _pathOf([_r(150, 229, 167, 238, 3)]);

// Pipes, each with a ring (valve) at its ends.
_PipeShape get _refillPipe => (
  body: _r(86.5, 80, 97.5, 127, 3),
  collars: [_r(83.5, 80, 100.5, 87, 2.5), _r(83.5, 119, 100.5, 126, 2.5)],
);
_PipeShape get _drainPipe => (
  body: _r(86.5, 194, 97.5, 239, 3),
  collars: [_r(83.5, 194, 100.5, 201, 2.5), _r(83.5, 232, 100.5, 239, 2.5)],
);
_PipeShape get _cleanPipe => (
  body: _r(127, 249, 138, 257, 3),
  collars: [_r(133, 246, 137, 260, 2)],
);

class _DiagramPainter extends CustomPainter {
  const _DiagramPainter({
    required this.levels,
    required this.refillOpen,
    required this.drainOpen,
    required this.collecting,
    required this.showSteam,
    required this.outline,
    required this.heatingOutline,
    required this.surface,
  });

  static const double width = 186;
  static const double height = 280;
  static const double _stroke = 2.5;
  static const double _badgeSize = 13;

  final _Levels levels;
  final bool refillOpen;
  final bool drainOpen;
  final bool collecting;
  final bool showSteam;
  final Color outline;
  final Color heatingOutline;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / width, size.height / height);

    // Pipes first, so the vessels sit on top and hide where they join.
    _drawPipe(
      canvas,
      _refillPipe,
      open: refillOpen,
      flowColor: AppBrand.waterLight,
    );
    _drawPipe(
      canvas,
      _drainPipe,
      open: drainOpen,
      flowColor: AppBrand.saltLight,
    );
    _drawPipe(
      canvas,
      _cleanPipe,
      open: collecting,
      flowColor: AppBrand.waterLight,
    );

    _drawVessel(
      canvas,
      body: _sourceBody,
      parts: _sourceParts,
      fill: levels.source,
      topColor: AppBrand.waterLight,
      bottomColor: AppBrand.waterDeep,
      outlineColor: outline,
      badge: (at: const Offset(59, 20), number: '1'),
    );

    _drawVessel(
      canvas,
      body: _heatingBody,
      parts: _heatingParts,
      fill: levels.heating,
      // The water turns salty-yellow as it nears the drain limit.
      topColor: Color.lerp(AppBrand.waterLight, AppBrand.saltLight, levels.salt)!,
      bottomColor: Color.lerp(AppBrand.waterDeep, AppBrand.saltDeep, levels.salt)!,
      outlineColor: heatingOutline,
      badge: (at: const Offset(40, 160), number: '2'),
    );
    _drawHeatingDetails(canvas);

    _drawVessel(
      canvas,
      body: _trayBody,
      fill: levels.tray,
      topColor: AppBrand.saltLight,
      bottomColor: AppBrand.saltDeep,
      outlineColor: outline,
      badge: (at: const Offset(14, 247.5), number: '3'),
    );

    _drawVessel(
      canvas,
      body: _cleanBody,
      parts: _cleanParts,
      fill: levels.clean,
      topColor: AppBrand.waterLight,
      bottomColor: AppBrand.waterDeep,
      outlineColor: outline,
    );

    canvas.restore();
  }

  void _drawPipe(
    Canvas canvas,
    _PipeShape pipe, {
    required bool open,
    required Color flowColor,
  }) {
    final stroke = _strokePaint(outline);
    final surfacePaint = Paint()..color = surface;

    canvas
      ..drawRRect(pipe.body, Paint()..color = open ? flowColor : surface)
      ..drawRRect(pipe.body, stroke);
    for (final collar in pipe.collars) {
      canvas
        ..drawRRect(collar, surfacePaint)
        ..drawRRect(collar, stroke);
    }
  }

  void _drawVessel(
    Canvas canvas, {
    required Path body,
    required double fill,
    required Color topColor,
    required Color bottomColor,
    required Color outlineColor,
    Path? parts,
    ({Offset at, String number})? badge,
  }) {
    final stroke = _strokePaint(outlineColor);
    final surfacePaint = Paint()..color = surface;

    // Caps and nozzles first; the body then covers the seam.
    if (parts != null) {
      canvas
        ..drawPath(parts, surfacePaint)
        ..drawPath(parts, stroke);
    }
    canvas.drawPath(body, surfacePaint);

    if (fill > 0) {
      final bounds = body.getBounds();
      final liquid = Rect.fromLTRB(
        bounds.left,
        bounds.bottom - bounds.height * fill,
        bounds.right,
        bounds.bottom,
      );
      canvas
        ..save()
        ..clipPath(body)
        ..drawRect(
          liquid,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topColor, bottomColor],
            ).createShader(liquid),
        )
        ..restore();
    }

    canvas.drawPath(body, stroke);
    if (badge != null) _drawBadge(canvas, badge.at, badge.number);
  }

  /// The divider inside the heating tank, and steam rising from it.
  void _drawHeatingDetails(Canvas canvas) {
    final divider = _strokePaint(heatingOutline)..strokeWidth = 2;
    canvas.drawLine(const Offset(92, 127), const Offset(92, 194), divider);

    if (!showSteam) return;
    final steam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = outline.withValues(alpha: 0.45);

    for (final x in const [114.0, 128.0, 141.0]) {
      final wisp = Path()
        ..moveTo(x, 123)
        ..cubicTo(x - 4, 117, x + 4, 112, x, 107)
        ..cubicTo(x - 4, 102, x + 4, 99, x, 95);
      canvas.drawPath(wisp, steam);
    }
  }

  /// Small numbered square, matching the badges on the cards below.
  void _drawBadge(Canvas canvas, Offset at, String number) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(at.dx, at.dy, _badgeSize, _badgeSize),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(rect, Paint()..color = outline);

    final text = TextPainter(
      text: TextSpan(
        text: number,
        style: TextStyle(
          color: surface,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, rect.center - Offset(text.width / 2, text.height / 2));
  }

  Paint _strokePaint(Color color) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = _stroke
    ..strokeJoin = StrokeJoin.round
    ..color = color;

  @override
  bool shouldRepaint(_DiagramPainter old) =>
      old.levels != levels ||
      old.refillOpen != refillOpen ||
      old.drainOpen != drainOpen ||
      old.collecting != collecting ||
      old.showSteam != showSteam ||
      old.outline != outline ||
      old.heatingOutline != heatingOutline ||
      old.surface != surface;
}