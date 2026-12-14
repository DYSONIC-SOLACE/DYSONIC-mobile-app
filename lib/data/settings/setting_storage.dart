import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_settings.dart';
import '../../core/notification_pref.dart';
import '../../theme/app_palette.dart';

class SettingsStorage {
  const SettingsStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _themeModeKey = 'settings.theme_mode';
  static const _paletteKey = 'settings.palette';
  static const _notificationsKey = 'settings.notifications';

  AppSettings read() {
    final savedNotifications = _prefs.getStringList(_notificationsKey);
    final byName = NotificationPref.values.asNameMap();

    return AppSettings(
      themeMode:
          ThemeMode.values.asNameMap()[_prefs.getString(_themeModeKey)] ??
          ThemeMode.system,
      palette:
          AppPalette.values.asNameMap()[_prefs.getString(_paletteKey)] ??
          AppPalette.standard,
      // null = never saved, so AppSettings falls back to the defaults.
      notifications: savedNotifications == null
          ? null
          : {
              for (final name in savedNotifications)
                if (byName[name] case final pref?) pref,
            },
    );
  }

  Future<void> write(AppSettings settings) async {
    await _prefs.setString(_themeModeKey, settings.themeMode.name);
    await _prefs.setString(_paletteKey, settings.palette.name);
    await _prefs.setStringList(_notificationsKey, [
      for (final pref in settings.notifications) pref.name,
    ]);
  }
}
