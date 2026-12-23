import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  const TokenStorage([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const _accessKey = 'access_token';

  Future<String?> readAccessToken() => _storage.read(key: _accessKey);

  Future<void> save({required String accessToken}) =>
      _storage.write(key: _accessKey, value: accessToken);

  Future<void> clear() => _storage.delete(key: _accessKey);
}