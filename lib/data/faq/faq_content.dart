import 'package:flutter/foundation.dart';

@immutable
class FaqItem {
  const FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;
}

/// The FAQs shown in Settings, in order. Edit the text here.
const faqItems = <FaqItem>[
  FaqItem(
    question: 'How does auto draining work?',
    answer:
        'The system watches the salt level and drains salty water to the '
        'drying tray before buildup starts.',
  ),
  FaqItem(
    question: 'Who controls the valves?',
    answer:
        'Your operator controls the valves in Manual mode. '
        'You can see their status here.',
  ),
  FaqItem(
    question: 'What are safety locks?',
    answer:
        'They stop the tanks from running dry or overflowing, and stop both '
        'valves from opening together.',
  ),
];
