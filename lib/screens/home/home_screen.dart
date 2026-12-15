import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../data/dashboard/dashboard_snapshot.dart';
import '../../providers/dashboard_providers.dart';
import '../../providers/session_provider.dart';
import '../../widget/async_value_view.dart';
import '../../widget/coming_soon.dart';
import '../../widget/notification_bell_button.dart';
import '../../widget/soft_gradient_background.dart';
import '../../widget/staggered_entrance.dart';
import 'widgets/dashboard_content.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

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
    final theme = ShadTheme.of(context);
    final user = ref.watch(sessionProvider)?.user;
    final firstName = (user?.name ?? '').trim().split(' ').first;

    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () => _refresh(ref),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                StaggeredEntrance(
                  index: 0,
                  offset: const Offset(0, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          firstName.isEmpty ? 'Hey there!' : 'Hey, $firstName!',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.h2.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      NotificationBellButton(
                        // TODO: drive hasUnread from a notifications provider.
                        onPressed: () => showComingSoon(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AsyncValueView<DashboardSnapshot>(
                  value: ref.watch(dashboardProvider),
                  onRetry: () => ref.invalidate(dashboardProvider),
                  data: (snapshot) => DashboardContent(snapshot: snapshot),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
