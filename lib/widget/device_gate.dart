import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../data/device/device_info.dart';
import '../providers/device_providers.dart';
import '../router/app_routes.dart';
import 'app_button.dart';
import 'app_tab_header.dart';
import 'async_value_view.dart';
import 'soft_gradient_background.dart';

/// Shows [child] only once a device is registered.
class DeviceGate extends ConsumerWidget {
  const DeviceGate({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = ref.watch(deviceInfoProvider);
    if (device.value != null) return child;

    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              AppTabHeader(title: title),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: AsyncValueView<DeviceInfo?>(
                      value: device,
                      onRetry: () => ref.invalidate(deviceInfoProvider),
                      data: (_) => const NoDeviceView(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NoDeviceView extends ConsumerWidget {
  const NoDeviceView({super.key});

  Future<void> _connect(BuildContext context, WidgetRef ref) async {
    final code = await context.push<String>(AppRoutes.scan);
    if (code == null || !context.mounted) return;

    final result = await ref
        .read(deviceRepositoryProvider)
        .registerDevice(code);
    if (!context.mounted) return;

    result.when(
      onSuccess: (_) => ref.invalidate(deviceInfoProvider),
      onFailure: (failure) => ShadToaster.of(
        context,
      ).show(ShadToast.destructive(description: Text(failure.message))),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ShadTheme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          LucideIcons.unplug,
          size: 56,
          color: theme.colorScheme.mutedForeground,
        ),
        const SizedBox(height: 20),
        Text(
          'You are not connected to a device yet.',
          textAlign: TextAlign.center,
          style: theme.textTheme.large,
        ),
        const SizedBox(height: 24),
        AppButton(
          label: 'Connect',
          expand: false,
          onPressed: () => _connect(context, ref),
        ),
      ],
    );
  }
}
