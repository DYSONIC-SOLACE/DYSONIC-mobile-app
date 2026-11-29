import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../providers/session_provider.dart';
import '../router/nav_destinations.dart';
import '../theme/app_motion.dart';
import '../theme/app_typography.dart';

class AppNavBar extends ConsumerWidget {
  const AppNavBar({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(sessionProvider)?.user.role;
    if (role == null) return const SizedBox.shrink();

    final colors = ShadTheme.of(context).colorScheme;
    final current = navigationShell.currentIndex;

    return Material(
      color: colors.card,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black26,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              // Keep the original index so hidden tabs don't shift branches.
              for (final (index, destination) in navDestinations.indexed)
                if (destination.isVisibleFor(role))
                  Expanded(
                    child: _NavItem(
                      destination: destination,
                      selected: index == current,
                      onTap: () => navigationShell.goBranch(
                        index,
                        // Tapping the active tab returns to its first page.
                        initialLocation: index == current,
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final foreground = selected
        ? colors.primaryForeground
        : colors.mutedForeground;
    final icon = destination.icon;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: AppMotion.medium,
            curve: AppMotion.emphasized,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? colors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: foreground),
              duration: AppMotion.medium,
              builder: (_, color, _) => icon != null
                  ? Icon(icon, size: 22, color: color)
                  : Text(
                      destination.label,
                      style: AppTypography.action.copyWith(
                        fontSize: 14,
                        color: color,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
