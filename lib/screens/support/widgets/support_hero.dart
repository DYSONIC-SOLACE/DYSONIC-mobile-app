import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../theme/app_brand.dart';

/// Yellow chat illustration, "How can we help?" and the short subtitle.
class SupportHero extends StatelessWidget {
  const SupportHero({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // Plain yellow is unreadable on the light gradient, so use a darker gold.
    final headingColor = isDark ? AppBrand.yellow : AppBrand.goldRing;

    return Column(
      children: [
        CustomPaint(
          size: const Size(100, 90),
          painter: _ChatBlobPainter(blob: AppBrand.yellow),
        ),
        const SizedBox(height: 16),
        Text(
          'How can we help?',
          textAlign: TextAlign.center,
          style: theme.textTheme.h4.copyWith(color: headingColor),
        ),
        const SizedBox(height: 8),
        Text(
          'Our team can help with your unit, alerts or account.',
          textAlign: TextAlign.center,
          style: theme.textTheme.muted,
        ),
      ],
    );
  }
}

/// Yellow blob with a white speech bubble. Drawn in code so it needs no
/// asset; swap for an SVG exported from Figma whenever you like.
class _ChatBlobPainter extends CustomPainter {
  const _ChatBlobPainter({required this.blob});

  final Color blob;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final blobPath = Path()
      ..moveTo(w * 0.50, h * 0.02)
      ..cubicTo(w * 0.82, h * 0.00, w * 1.00, h * 0.30, w * 0.96, h * 0.58)
      ..cubicTo(w * 0.92, h * 0.88, w * 0.62, h * 1.00, w * 0.36, h * 0.94)
      ..cubicTo(w * 0.08, h * 0.88, w * 0.00, h * 0.60, w * 0.08, h * 0.38)
      ..cubicTo(w * 0.16, h * 0.14, w * 0.30, h * 0.04, w * 0.50, h * 0.02)
      ..close();
    canvas.drawPath(blobPath, Paint()..color = blob);

    final bubble = Path()
      ..addRect(Rect.fromLTWH(w * 0.18, h * 0.22, w * 0.62, h * 0.42))
      ..moveTo(w * 0.30, h * 0.64)
      ..lineTo(w * 0.30, h * 0.80)
      ..lineTo(w * 0.48, h * 0.64)
      ..close();
    canvas.drawPath(bubble, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_ChatBlobPainter old) => old.blob != blob;
}
