import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../data/legal/legal_document.dart';
import '../../theme/app_brand.dart';

/// Renders one [LegalBlock] (paragraph or list).
class LegalBlockView extends StatelessWidget {
  const LegalBlockView({super.key, required this.block});

  final LegalBlock block;

  static const double _markerWidth = 24;

  @override
  Widget build(BuildContext context) {
    return switch (block) {
      LegalParagraph(:final text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _LegalText(text: text),
      ),
      LegalList(:final items, :final ordered) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, item) in items.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: _markerWidth,
                    child: _LegalText(text: ordered ? '${index + 1}.' : '•'),
                  ),
                  Expanded(
                    child: _LegalText(text: item.text, lead: item.lead),
                  ),
                ],
              ),
            ),
        ],
      ),
    };
  }
}

class _LegalText extends StatelessWidget {
  const _LegalText({required this.text, this.lead});

  final String text;
  final String? lead;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final style = theme.textTheme.small.copyWith(
      fontWeight: FontWeight.w400,
      height: 1.55,
      color: theme.colorScheme.foreground.withValues(alpha: 0.8),
    );
    final bold = style.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.foreground,
    );

    return Text.rich(
      TextSpan(
        style: style,
        children: [
          if (lead != null) TextSpan(text: '$lead ', style: bold),
          ..._withBoldBrand(text, bold),
        ],
      ),
    );
  }

  /// Splits [source] so every occurrence of the brand name is bold.
  List<InlineSpan> _withBoldBrand(String source, TextStyle bold) {
    final spans = <InlineSpan>[];
    var start = 0;
    while (true) {
      final match = source.indexOf(AppBrand.name, start);
      if (match < 0) break;
      if (match > start)
        spans.add(TextSpan(text: source.substring(start, match)));
      spans.add(TextSpan(text: AppBrand.name, style: bold));
      start = match + AppBrand.name.length;
    }
    if (start < source.length)
      spans.add(TextSpan(text: source.substring(start)));
    return spans;
  }
}
