import 'package:flutter/material.dart';

import '../../../data/dashboard/dashboard_snapshot.dart';
import '../../../widget/staggered_entrance.dart';
import '../dashboard_presentation.dart';
import 'drain_insight_cards.dart';
import 'energy_gauge.dart';
import 'metric_card.dart';

class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key, required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    // To add a block: add an entry here.
    final blocks = <Widget>[
      EnergyGauge(energy: snapshot.energy, updatedAt: snapshot.updatedAt),
      MetricGrid(tiles: snapshot.toMetricTiles()),
      DrainInsightCards(
        risk: snapshot.buildupRisk,
        nextDrain: snapshot.nextDrain,
      ),
    ];

    return Column(
      children: [
        for (final (index, block) in blocks.indexed)
          StaggeredEntrance(
            index: index,
            offset: const Offset(0, 16),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: block,
            ),
          ),
      ],
    );
  }
}
