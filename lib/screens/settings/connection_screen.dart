import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../data/device/device_info.dart';
import '../../providers/device_providers.dart';
import '../../router/app_routes.dart';
import '../../widget/app_info_row.dart';
import '../../widget/app_section.dart';
import '../../widget/app_status_pill.dart';
import '../../widget/async_value_view.dart';
import '../../widget/device_gate.dart';
import '../../widget/soft_gradient_background.dart';
import '../../widget/staggered_entrance.dart';
import '../status/widgets/status_tone.dart';
import 'widgets/settings_surface.dart';

class ConnectionScreen extends ConsumerWidget {
  const ConnectionScreen({super.key});

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.settings);

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(deviceInfoProvider);
    try {
      await ref.read(deviceInfoProvider.future);
    } on Object {
      // The error card already shows the failure.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ShadTheme.of(context);

    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          centerTitle: true,
          title: Text('Connection & Data', style: theme.textTheme.h4),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(LucideIcons.chevronLeft),
            onPressed: () => _back(context),
          ),
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () => _refresh(ref),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                AsyncValueView<DeviceInfo?>(
                  value: ref.watch(deviceInfoProvider),
                  onRetry: () => ref.invalidate(deviceInfoProvider),
                  data: (info) => info == null
                      ? const NoDeviceView()
                      : StaggeredEntrance(
                          index: 0,
                          offset: const Offset(0, 16),
                          child: _DeviceSection(info: info),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeviceSection extends StatelessWidget {
  const _DeviceSection({required this.info});

  final DeviceInfo info;

  @override
  Widget build(BuildContext context) {
    final border = ShadTheme.of(context).colorScheme.border;

    // To add a row: add an entry here (and its data to DeviceInfo).
    final rows = <Widget>[
      AppInfoRow(label: 'Device Connected', value: info.deviceId),
      AppInfoRow(
        label: 'Device Connection',
        trailing: AppStatusPill(
          info.connection.label,
          tone: info.connection.tone,
        ),
      ),
    ];

    return AppSection(
      title: 'Device',
      children: [
        SettingsSurface(
          child: Column(
            children: [
              for (final (index, row) in rows.indexed) ...[
                if (index > 0) Divider(height: 1, color: border),
                row,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

extension on DeviceConnection {
  String get label => switch (this) {
    DeviceConnection.online => 'Online',
    DeviceConnection.offline => 'Offline',
  };

  StatusTone get tone => switch (this) {
    DeviceConnection.online => StatusTone.good,
    DeviceConnection.offline => StatusTone.critical,
  };
}
