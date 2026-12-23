import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../router/app_routes.dart';
import '../../widget/soft_gradient_background.dart';
import '../../widget/staggered_entrance.dart';
import 'security_groups.dart';
import 'widgets/settings_group_section.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.settings);

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    const entranceOffset = Offset(0, 16);

    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          centerTitle: true,
          title: Text('Password & Security', style: theme.textTheme.h4),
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
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              for (final (index, group) in securityGroups.indexed)
                StaggeredEntrance(
                  index: index,
                  offset: entranceOffset,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: SettingsGroupSection(group: group),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
