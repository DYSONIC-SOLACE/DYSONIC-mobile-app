import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../theme/app_brand.dart';
import 'status_tone.dart';

@immutable
class StatusRowData {
  const StatusRowData({
    required this.label,
    required this.value,
    this.tone = StatusTone.neutral,
  });

  final String label;
  final String value;
  final StatusTone tone;
}

/// Label/value rows separated by thin gold lines.
class StatusRowList extends StatelessWidget {
  const StatusRowList({
    super.key,
    required this.rows,
    this.dividerAbove = false,
  });

  final List<StatusRowData> rows;
  final bool dividerAbove;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final divider = Divider(
      height: 1,
      thickness: 1,
      color: AppBrand.goldBorder.withValues(alpha: 0.6),
    );

    return Column(
      children: [
        if (dividerAbove) divider,
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) divider,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(child: Text(row.label, style: theme.textTheme.small)),
                Text(
                  row.value,
                  style: theme.textTheme.small.copyWith(
                    color: row.tone.resolve(theme),
                    fontWeight: row.tone == StatusTone.neutral
                        ? FontWeight.w400
                        : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
