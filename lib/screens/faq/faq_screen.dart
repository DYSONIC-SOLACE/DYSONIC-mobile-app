import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../data/faq/faq_content.dart';
import '../../router/app_routes.dart';
import '../../theme/app_brand.dart';
import '../../widget/soft_gradient_background.dart';
import '../../widget/staggered_entrance.dart';
import '../settings/widgets/settings_surface.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.settings);

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final divider = AppBrand.yellow.withValues(alpha: 0.6);

    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          centerTitle: true,
          title: Text('FAQs', style: theme.textTheme.h4),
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
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              StaggeredEntrance(
                index: 0,
                offset: const Offset(0, 16),
                child: SettingsSurface(
                  child: Column(
                    children: [
                      for (final (index, item) in faqItems.indexed) ...[
                        if (index > 0) Divider(height: 1, color: divider),
                        _FaqTile(item: item),
                      ],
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

/// One question. Tap to show or hide the answer; each tile opens on its own,
/// so all of them can be open at once.
class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.item});

  final FaqItem item;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final textColor = theme.colorScheme.foreground;

    return ExpansionTile(
      // No built-in borders: the screen draws its own yellow dividers.
      shape: const Border(),
      collapsedShape: const Border(),
      iconColor: AppBrand.goldBorder,
      collapsedIconColor: AppBrand.goldBorder,
      textColor: textColor,
      collapsedTextColor: textColor,
      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      expandedAlignment: Alignment.centerLeft,
      title: Text(
        item.question,
        style: theme.textTheme.small.copyWith(fontWeight: FontWeight.w600),
      ),
      children: [Text(item.answer, style: theme.textTheme.muted)],
    );
  }
}
