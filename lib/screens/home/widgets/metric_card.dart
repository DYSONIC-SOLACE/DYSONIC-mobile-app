import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../theme/app_brand.dart';
import '../../../widget/info_tooltip.dart';
import '../../status/widgets/status_tone.dart';

/// Everything one metric card needs. Add a card = add one of these.
@immutable
class MetricTileData {
  const MetricTileData({
    required this.icon,
    required this.label,
    required this.value,
    this.unit,
    this.caption,
    this.captionTone,
    this.highlighted = false,
    this.infoText,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? unit;
  final String? caption;

  /// null = muted caption.
  final StatusTone? captionTone;
  final bool highlighted;

  /// When set, an ⓘ tooltip appears in the card header.
  final String? infoText;
}

/// Lays tiles out in rows of [columns], all cards in a row the same height.
class MetricGrid extends StatelessWidget {
  const MetricGrid({
    super.key,
    required this.tiles,
    this.columns = 2,
    this.spacing = 14,
  });

  final List<MetricTileData> tiles;
  final int columns;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      for (var start = 0; start < tiles.length; start += columns)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < columns; i++) ...[
                if (i > 0) SizedBox(width: spacing),
                Expanded(
                  child: start + i < tiles.length
                      ? MetricCard(data: tiles[start + i])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
    ];

    return Column(
      children: [
        for (final (index, row) in rows.indexed)
          Padding(
            padding: EdgeInsets.only(
              bottom: index == rows.length - 1 ? 0 : spacing,
            ),
            child: row,
          ),
      ],
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.data});

  final MetricTileData data;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final background = data.highlighted
        ? Color.alphaBlend(
            AppBrand.yellow.withValues(alpha: isDark ? 0.22 : 0.7),
            colors.card,
          )
        : colors.card;
    final captionColor =
        data.captionTone?.resolve(theme) ?? colors.mutedForeground;

    return Material(
      color: background,
      elevation: 3,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _IconBadge(icon: data.icon),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    data.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.small.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colors.mutedForeground,
                    ),
                  ),
                ),
                if (data.infoText case final info?) InfoTooltip(message: info),
              ],
            ),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                text: data.value,
                style: theme.textTheme.h2.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: colors.foreground,
                ),
                children: [
                  if (data.unit != null)
                    TextSpan(
                      text: ' ${data.unit}',
                      style: theme.textTheme.large.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                ],
              ),
            ),
            if (data.caption case final caption?) ...[
              const SizedBox(height: 4),
              Text(
                caption,
                style: theme.textTheme.small.copyWith(
                  color: captionColor,
                  fontWeight: data.captionTone == null
                      ? FontWeight.w400
                      : FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.card.withValues(alpha: 0.6),
        border: Border.all(color: AppBrand.goldBorder.withValues(alpha: 0.6)),
      ),
      child: Icon(icon, size: 16, color: colors.foreground),
    );
  }
}
