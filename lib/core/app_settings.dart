import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import 'notification_pref.dart';

@immutable
class AppSettings {
  AppSettings({
    this.themeMode = ThemeMode.system,
    this.palette = AppPalette.standard,
    Set<NotificationPref>? notifications,
  }) : notifications = Set.unmodifiable(
         notifications ?? NotificationPref.defaults,
       );

  final ThemeMode themeMode;
  final AppPalette palette;

  /// The notification types that are switched on.
  final Set<NotificationPref> notifications;

  bool isEnabled(NotificationPref pref) => notifications.contains(pref);

  AppSettings copyWith({
    ThemeMode? themeMode,
    AppPalette? palette,
    Set<NotificationPref>? notifications,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      palette: palette ?? this.palette,
      notifications: notifications ?? this.notifications,
    );
  }
}
