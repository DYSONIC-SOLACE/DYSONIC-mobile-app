import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../router/app_routes.dart';
import '../../widget/app_button.dart';
import '../../widget/blob_badge.dart';
import '../../widget/staggered_entrance.dart';
import 'widgets/scan_scaffold.dart';

/// "Scan QR Code" intro. Pops with the scanned text when the scan succeeds.
class ScanIntroScreen extends StatelessWidget {
  const ScanIntroScreen({super.key});

  Future<void> _start(BuildContext context) async {
    final code = await context.push<String>(AppRoutes.scanCamera);
    if (code == null || !context.mounted) return;
    if (context.canPop()) context.pop(code);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    const offset = Offset(0, 16);

    return ScanScaffold(
      onBack: () => context.go(AppRoutes.home),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(flex: 5),
          const StaggeredEntrance(
            index: 0,
            offset: offset,
            child: Center(
              child: BlobBadge(
                child: Icon(
                  LucideIcons.scanQrCode,
                  size: 48,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          StaggeredEntrance(
            index: 1,
            offset: offset,
            child: Text(
              'Scan QR Code',
              textAlign: TextAlign.center,
              style: theme.textTheme.h3.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          StaggeredEntrance(
            index: 2,
            offset: offset,
            child: Text(
              'Quickly scan your QR code to connect to your device',
              textAlign: TextAlign.center,
              style: theme.textTheme.small.copyWith(
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
          ),
          const Spacer(flex: 6),
          StaggeredEntrance(
            index: 3,
            offset: offset,
            child: Center(
              child: AppButton(
                label: "Let's start",
                expand: false,
                onPressed: () => _start(context),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
