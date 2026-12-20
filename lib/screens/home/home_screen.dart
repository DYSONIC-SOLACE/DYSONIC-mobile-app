import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/dashboard/dashboard_snapshot.dart';
import '../../providers/dashboard_providers.dart';
import '../../providers/session_provider.dart';
import '../../widget/async_value_view.dart';
import '../../widget/soft_gradient_background.dart';
import 'widgets/dashboard_content.dart';
import '../../widget/app_tab_header.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const double _horizontalPadding = 24;

  Future<void> _refresh(WidgetRef ref) async {
    // Throw away the old result, then wait for the new one to load.
    ref.invalidate(dashboardProvider);
    try {
      await ref.read(dashboardProvider.future);
    } on Object {
      // The error card already shows the failure.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firstName = (ref.watch(sessionProvider)?.user.name ?? '')
        .trim()
        .split(' ')
        .first;

    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              AppTabHeader(
                title: firstName.isEmpty ? 'Hey there!' : 'Hey, $firstName!',
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _refresh(ref),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: [
                      AsyncValueView<DashboardSnapshot>(
                        value: ref.watch(dashboardProvider),
                        onRetry: () => ref.invalidate(dashboardProvider),
                        data: (snapshot) =>
                            DashboardContent(snapshot: snapshot),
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
