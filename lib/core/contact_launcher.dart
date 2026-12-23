import 'package:url_launcher/url_launcher.dart';

/// Opens external apps (mail, dialer). Returns false instead of throwing so
/// callers can fall back gracefully.
abstract final class ContactLauncher {
  static Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }
}
