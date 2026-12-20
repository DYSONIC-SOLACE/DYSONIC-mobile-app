import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Heading above a group of cards or rows ("System Settings", "Reach us"...).
class AppSectionTitle extends StatelessWidget {
  const AppSectionTitle(this.title, {super.key, this.color});

  final String title;

  /// Overrides the text color, e.g. destructive for a danger zone.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: theme.textTheme.large.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}