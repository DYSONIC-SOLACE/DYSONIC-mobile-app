import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../widget/brand_logo.dart';
import '../../../widget/staggered_entrance.dart';

class AuthCard extends StatelessWidget {
  const AuthCard({
    super.key,
    required this.title,
    required this.description,
    required this.child,
    this.footer,
  });

  final String title;
  final String description;
  final Widget child;
  final Widget? footer;

  static const _offset = Offset(0, 16);

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StaggeredEntrance(
          index: 0,
          offset: _offset,
          child: Column(
            children: [
              const BrandLogo(),
              const SizedBox(height: 32),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.h2,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.muted,
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        StaggeredEntrance(index: 1, offset: _offset, child: child),
        if (footer != null) ...[
          const SizedBox(height: 16),
          StaggeredEntrance(index: 2, offset: _offset, child: footer!),
        ],
      ],
    );
  }
}
