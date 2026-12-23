import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/formatters.dart';
import '../../data/status/system_status.dart';
import '../../providers/status_providers.dart';
import '../../widget/app_tab_header.dart';
import '../../widget/async_value_view.dart';
import '../../widget/soft_gradient_background.dart';
import '../../widget/staggered_entrance.dart';
import 'status_presentation.dart';
import 'widgets/level_blocks.dart';
import 'widgets/status_card.dart';
import 'widgets/status_row_list.dart';
import 'widgets/system_diagram.dart';

class StatusScreen extends ConsumerWidget {
  const StatusScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    try {
      await ref.refresh(systemStatusProvider.future);
    } on Object {
      // The error card already shows the failure.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              const AppTabHeader(title: 'Status'),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _refresh(ref),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    children: [
                      AsyncValueView<SystemStatus>(
                        value: ref.watch(systemStatusProvider),
                        onRetry: () => ref.invalidate(systemStatusProvider),
                        data: (status) => _StatusBody(status: status),
                      ),
                    ],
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

class _StatusBody extends StatelessWidget {
  const _StatusBody({required this.status});

  final SystemStatus status;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        StaggeredEntrance(
          index: 0,
          offset: const Offset(0, 16),
          child: SystemDiagram(status: status),
        ),
        const SizedBox(height: 24),
        _StatusCards(status: status),
      ],
    );
  }
}

class _StatusCards extends StatelessWidget {
  const _StatusCards({required this.status});

  final SystemStatus status;

  @override
  Widget build(BuildContext context) {
    // To add a card: add an entry here (and its data to SystemStatus).
    final cards = <Widget>[
      _SourceTankCard(tank: status.sourceTank),
      _HeatingTankCard(tank: status.heatingTank),
      _DryingTrayCard(tray: status.dryingTray),
      _DesalinatedCard(
        water: status.desalinatedWater,
        state: status.cleanWater,
      ),
    ];

    return Column(
      children: [
        for (final (index, card) in cards.indexed)
          StaggeredEntrance(
            index: index + 1,
            offset: const Offset(0, 16),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: card,
            ),
          ),
      ],
    );
  }
}

class _SourceTankCard extends StatelessWidget {
  const _SourceTankCard({required this.tank});

  final SourceWaterTank tank;

  @override
  Widget build(BuildContext context) {
    return StatusCard(
      index: 1,
      title: 'Source Water Tank',
      badge: const StatusBadge('Top tank'),
      children: [
        WaterLevelBlock(level: tank.water),
        const SizedBox(height: 8),
        StatusRowList(
          rows: [
            StatusRowData(
              label: 'Refilling Valve',
              value: tank.refillValve.label,
              tone: tank.refillValve.tone,
            ),
          ],
        ),
      ],
    );
  }
}

class _HeatingTankCard extends StatelessWidget {
  const _HeatingTankCard({required this.tank});

  final HeatingTank tank;

  @override
  Widget build(BuildContext context) {
    return StatusCard(
      index: 2,
      title: 'Heating Tank',
      badge: StatusBadge(tank.condition.label, tone: tank.condition.tone),
      children: [
        WaterLevelBlock(level: tank.water),
        const SizedBox(height: 14),
        SaltLevelBlock(tank: tank),
        const SizedBox(height: 8),
        StatusRowList(
          dividerAbove: true,
          rows: [
            StatusRowData(
              label: 'Draining Valve',
              value: tank.drainValve.label,
              tone: tank.drainValve.tone,
            ),
          ],
        ),
      ],
    );
  }
}

class _DryingTrayCard extends StatelessWidget {
  const _DryingTrayCard({required this.tray});

  final SaltDryingTray tray;

  @override
  Widget build(BuildContext context) {
    final lastDrain = tray.lastDrain;

    return StatusCard(
      index: 3,
      title: 'Salt Drying Tray',
      badge: StatusBadge(tray.phase.label, tone: tray.phase.tone),
      children: [
        StatusRowList(
          rows: [
            StatusRowData(
              label: 'Last Drain',
              value: lastDrain == null
                  ? '—'
                  : Formatters.relativeDayTime(lastDrain),
            ),
            StatusRowData(
              label: 'Incoming salt level',
              value: Formatters.ppm(tray.incomingSaltPpm),
            ),
          ],
        ),
      ],
    );
  }
}

class _DesalinatedCard extends StatelessWidget {
  const _DesalinatedCard({required this.water, required this.state});

  final TankLevel water;
  final CleanWaterState state;

  @override
  Widget build(BuildContext context) {
    return StatusCard(
      index: 4,
      title: 'Desalinated Chamber',
      badge: StatusBadge(state.label),
      children: [WaterLevelBlock(level: water)],
    );
  }
}
