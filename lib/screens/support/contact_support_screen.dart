import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/contact_launcher.dart';
import '../../router/app_routes.dart';
import '../../theme/app_brand.dart';
import '../../widget/soft_gradient_background.dart';
import '../../widget/staggered_entrance.dart';
import '../settings/widgets/settings_surface.dart';
import 'support_contacts.dart';
import 'widgets/support_contact_tile.dart';
import 'widgets/support_hero.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.settings);

  /// Opens the mail app / dialer. If the device can't, copy the value instead.
  Future<void> _open(BuildContext context, SupportContact contact) async {
    final uri = contact.uri;
    if (uri == null) return;

    final launched = await ContactLauncher.open(uri);
    if (launched || !context.mounted) return;

    await Clipboard.setData(ClipboardData(text: contact.value));
    if (!context.mounted) return;
    ShadToaster.of(
      context,
    ).show(ShadToast(description: Text('${contact.label} copied.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final divider = AppBrand.yellow.withValues(alpha: 0.6);
    final sectionColor = isDark ? AppBrand.yellow : AppBrand.goldText;
    const entranceOffset = Offset(0, 16);

    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          centerTitle: true,
          title: Text('Contact Support', style: theme.textTheme.h4),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(LucideIcons.chevronLeft),
            onPressed: () => _back(context),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              const StaggeredEntrance(
                index: 0,
                offset: entranceOffset,
                child: SupportHero(),
              ),
              const SizedBox(height: 32),
              StaggeredEntrance(
                index: 1,
                offset: entranceOffset,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 12),
                      child: Text(
                        'Reach us',
                        style: theme.textTheme.large.copyWith(
                          color: sectionColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SettingsSurface(
                      child: Column(
                        children: [
                          for (final (index, contact)
                              in supportContacts.indexed) ...[
                            if (index > 0) Divider(height: 1, color: divider),
                            SupportContactTile(
                              contact: contact,
                              onTap: contact.uri == null
                                  ? null
                                  : () => _open(context, contact),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
