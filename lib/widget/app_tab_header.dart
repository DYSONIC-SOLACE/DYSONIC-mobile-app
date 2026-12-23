import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'staggered_entrance.dart';

/// Page title for the bottom-nav tabs (Home, Status, Settings).
///
/// Sits outside the scroll view so it stays pinned. Every tab uses this,
/// so sizes and padding stay identical.
class AppTabHeader extends StatelessWidget {
  const AppTabHeader({super.key, required this.title});

  final String title;

  static const EdgeInsets padding = EdgeInsets.fromLTRB(24, 16, 24, 16);
  static const double _height = 40;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Padding(
      padding: padding,
      child: StaggeredEntrance(
        index: 0,
        offset: const Offset(0, 16),
        child: SizedBox(
          height: _height,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.h2.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
