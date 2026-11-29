import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../data/legal/legal_document.dart';
import '../../router/app_routes.dart';
import '../../widget/staggered_entrance.dart';
import 'legal_block_view.dart';

/// Read-only screen that shows any [LegalDocument].
class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.document});

  final LegalDocument document;

  void _back(BuildContext context) {
    // Falls back to home when opened without a previous page (deep link).
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    const entranceOffset = Offset(0, 16);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(LucideIcons.chevronLeft),
          onPressed: () => _back(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SelectionArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: [
                  StaggeredEntrance(
                    index: 0,
                    offset: entranceOffset,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Text(
                        document.title,
                        style: theme.textTheme.h3.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  for (final (index, section) in document.sections.indexed)
                    StaggeredEntrance(
                      index: index + 1,
                      offset: entranceOffset,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (section.heading != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  section.heading!,
                                  style: theme.textTheme.small.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            for (final block in section.blocks)
                              LegalBlockView(block: block),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
