abstract final class Env {
  /// Run with: --dart-define=API_BASE_URL=https://api.yourapp.com
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.example.com',
  );

  /// Must be the *Web* OAuth client ID, the same value as GOOGLE_CLIENT_ID
  /// on the backend.
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  /// Mocks are on in debug and off in release.
  /// Override with --dart-define=USE_MOCK=false.
  static const useMock = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: !bool.fromEnvironment('dart.vm.product'),
  );
}