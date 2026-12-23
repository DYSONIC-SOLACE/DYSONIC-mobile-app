import 'package:dio/dio.dart';

import 'api_paths.dart';
import 'env.dart';
import 'token_storage.dart';

Dio createApiClient(
  TokenStorage tokenStorage, {
  required Future<void> Function() onSessionExpired,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'x-client': 'mobile'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStorage.readAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final request = error.requestOptions;
        if (error.response?.statusCode == 401 &&
            request.headers.containsKey('Authorization') &&
            !ApiPaths.keepSessionOn401.contains(request.path)) {
          await onSessionExpired();
        }
        handler.next(error);
      },
    ),
  );

  return dio;
}