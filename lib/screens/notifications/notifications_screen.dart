import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../router/app_routes.dart';
import '../../theme/app_brand.dart';
import '../../widget/soft_gradient_background.dart';
import '../../widget/staggered_entrance.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.home);

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          centerTitle: true,
          title: Text('Notifications', style: theme.textTheme.h4),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(LucideIcons.chevronLeft),
            onPressed: () => _back(context),
          ),
        ),
        body: const SafeArea(
          // TODO: when notifications exist, show the "Mark all as read" pill
          // and the list here, and keep _EmptyState for the empty case.
          child: _EmptyState(),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final iconColor = isDark ? AppBrand.yellow : AppBrand.goldText;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: StaggeredEntrance(
          index: 0,
          offset: const Offset(0, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppBrand.yellow.withValues(alpha: 0.35),
                ),
                child: Icon(LucideIcons.bellOff, size: 32, color: iconColor),
              ),
              const SizedBox(height: 16),
              Text(
                'No notifications yet',
                textAlign: TextAlign.center,
                style: theme.textTheme.large.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Alerts about your unit will show up here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}