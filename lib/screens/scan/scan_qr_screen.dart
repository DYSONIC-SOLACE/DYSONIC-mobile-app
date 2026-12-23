import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../widget/app_button.dart';
import 'widgets/device_code_dialog.dart';
import 'widgets/scan_scaffold.dart';

class ScanQrScreen extends StatefulWidget {
  const ScanQrScreen({super.key});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    final value = capture.barcodes
        .map((b) => b.rawValue)
        .firstWhere((v) => v != null && v.isNotEmpty, orElse: () => null);
    if (value == null) return;

    _handled = true;
    context.pop(value);
  }

  Future<void> _enterCode() async {
    _handled = true; // ignore camera scans while the modal is open
    final code = await showDeviceCodeDialog(context);
    if (!mounted) return;

    if (code == null) {
      _handled = false;
      return;
    }
    context.pop(code);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return ScanScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 40),
          Text(
            'Scan QR Code',
            style: theme.textTheme.h3.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Position the QR code within that frame to continue.',
            style: theme.textTheme.small.copyWith(
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
          const Spacer(),
          Center(
            child: _ScanFrame(controller: _controller, onDetect: _onDetect),
          ),
          const Spacer(flex: 2),
          Center(
            child: AppButton(
              label: 'Enter Device Code',
              expand: false,
              icon: const Icon(LucideIcons.qrCode, size: 16),
              onPressed: _enterCode,
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// Rounded translucent tile with the live camera and white corner brackets.
class _ScanFrame extends StatelessWidget {
  const _ScanFrame({required this.controller, required this.onDetect});

  final MobileScannerController controller;
  final void Function(BarcodeCapture) onDetect;

  static const _size = 260.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.all(22),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: MobileScanner(
                  controller: controller,
                  onDetect: onDetect,
                  errorBuilder: (context, error) => const _CameraError(),
                ),
              ),
            ),
            const IgnorePointer(
              child: CustomPaint(painter: _BracketsPainter()),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.cameraOff, color: Colors.white, size: 28),
          const SizedBox(height: 8),
          Text(
            'Camera unavailable. Allow camera access or enter the device code.',
            textAlign: TextAlign.center,
            style: ShadTheme.of(
              context,
            ).textTheme.small.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _BracketsPainter extends CustomPainter {
  const _BracketsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 8.0;
    const arm = 40.0;
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final l = inset;
    final t = inset;
    final r = size.width - inset;
    final b = size.height - inset;

    Path corner(double x, double y, double dx, double dy) => Path()
      ..moveTo(x + dx * arm, y)
      ..lineTo(x, y)
      ..lineTo(x, y + dy * arm);

    canvas
      ..drawPath(corner(l, t, 1, 1), paint)
      ..drawPath(corner(r, t, -1, 1), paint)
      ..drawPath(corner(l, b, 1, -1), paint)
      ..drawPath(corner(r, b, -1, -1), paint);
  }

  @override
  bool shouldRepaint(_BracketsPainter old) => false;
}
