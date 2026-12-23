import 'package:flutter/material.dart';

import '../theme/app_brand.dart';

/// A yellow blob with [child] centered on top (used for illustrations).
class BlobBadge extends StatelessWidget {
  const BlobBadge({
    super.key,
    required this.child,
    this.size = const Size(110, 100),
  });

  final Widget child;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: size,
      child: CustomPaint(
        painter: const _BlobPainter(AppBrand.yellow),
        child: Center(child: child),
      ),
    );
  }
}

class _BlobPainter extends CustomPainter {
  const _BlobPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.50, h * 0.02)
      ..cubicTo(w * 0.82, h * 0.00, w * 1.00, h * 0.30, w * 0.96, h * 0.58)
      ..cubicTo(w * 0.92, h * 0.88, w * 0.62, h * 1.00, w * 0.36, h * 0.94)
      ..cubicTo(w * 0.08, h * 0.88, w * 0.00, h * 0.60, w * 0.08, h * 0.38)
      ..cubicTo(w * 0.16, h * 0.14, w * 0.30, h * 0.04, w * 0.50, h * 0.02)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BlobPainter old) => old.color != color;
}
