import 'package:flutter/foundation.dart';

/// A full legal document (Terms, Privacy Policy, ...).
@immutable
class LegalDocument {
  const LegalDocument({required this.title, required this.sections});

  final String title;
  final List<LegalSection> sections;
}

/// A bold heading (optional) followed by its content blocks.
@immutable
class LegalSection {
  const LegalSection({this.heading, required this.blocks});

  final String? heading;
  final List<LegalBlock> blocks;
}

/// Content blocks. Add a new subtype here (and a case in LegalBlockView)
/// to support a new kind of content.
sealed class LegalBlock {
  const LegalBlock();
}

class LegalParagraph extends LegalBlock {
  const LegalParagraph(this.text);

  final String text;
}

class LegalList extends LegalBlock {
  const LegalList(this.items, {this.ordered = false});

  final List<LegalItem> items;

  /// true = "1. 2. 3.", false = bullets.
  final bool ordered;
}

class LegalItem {
  const LegalItem(this.text, {this.lead});

  /// Optional bold lead-in, e.g. "Data Minimization:".
  final String? lead;
  final String text;
}
