import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../widget/staggered_entrance.dart';

/// Greeting row with the notification bell. Pinned above the scrolling
/// dashboard content.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.name,
    this.padding = EdgeInsets.zero,
  });

  /// Full name of the signed-in user. Only the first word is shown.
  final String? name;
  final EdgeInsetsGeometry padding;

  String get _greeting {
    final firstName = (name ?? '').trim().split(' ').first;
    return firstName.isEmpty ? 'Hey there!' : 'Hey, $firstName!';
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Padding(
      padding: padding,
      child: StaggeredEntrance(
        index: 0,
        offset: const Offset(0, 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _greeting,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.h2.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}