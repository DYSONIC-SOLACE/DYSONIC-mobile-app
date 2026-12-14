import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_settings.dart';
import '../core/notification_pref.dart';
import '../data/settings/setting_storage.dart';
import '../theme/app_palette.dart';

/// Overridden in main() with the loaded instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override sharedPreferencesProvider.'),
);

final settingsStorageProvider = Provider<SettingsStorage>(
  (ref) => SettingsStorage(ref.watch(sharedPreferencesProvider)),
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(settingsStorageProvider).read();

  Future<void> setThemeMode(ThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));

  Future<void> setPalette(AppPalette palette) =>
      _update(state.copyWith(palette: palette));

  Future<void> setNotification(NotificationPref pref, {required bool enabled}) {
    final next = {...state.notifications};
    if (enabled) {
      next.add(pref);
    } else {
      next.remove(pref);
    }
    return _update(state.copyWith(notifications: next));
  }

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(settingsStorageProvider).write(next);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
