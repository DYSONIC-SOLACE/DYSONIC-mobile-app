import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'status_tone.dart';

/// Numbered card with a title, a right-aligned badge, and any content.
class StatusCard extends StatelessWidget {
  const StatusCard({
    super.key,
    required this.index,
    required this.title,
    required this.badge,
    required this.children,
  });

  final int index;
  final String title;
  final Widget badge;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.card,
      elevation: 3,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _IndexBadge(index: index),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.h4.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                badge,
              ],
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _IndexBadge extends StatelessWidget {
  const _IndexBadge({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.colorScheme.mutedForeground,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        '$index',
        style: theme.textTheme.small.copyWith(
          color: theme.colorScheme.card,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Short label at the right of a card header ("Critical", "Top tank").
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.text, {super.key, this.tone});

  final String text;

  /// null = muted, for labels that are not a state.
  final StatusTone? tone;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Text(
      text,
      style: theme.textTheme.small.copyWith(
        fontWeight: FontWeight.w600,
        color: tone?.resolve(theme) ?? theme.colorScheme.mutedForeground,
      ),
    );
  }
}
