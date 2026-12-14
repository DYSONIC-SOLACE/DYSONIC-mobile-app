/// Notification types the user can switch on or off.
/// To add one: add a value here. The Preference screen picks it up.
enum NotificationPref {
  push('Push notifications', defaultEnabled: true),
  drainingComplete('Draining complete'),
  saltAndTemperatureAlerts('Salt and temperature alerts'),
  activityUpdates('Activity updates', defaultEnabled: true);

  const NotificationPref(this.label, {this.defaultEnabled = false});

  final String label;

  /// On for a user who has never changed this setting.
  final bool defaultEnabled;

  static Set<NotificationPref> get defaults => {
    for (final pref in values)
      if (pref.defaultEnabled) pref,
  };
}
