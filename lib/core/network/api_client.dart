import 'package:dio/dio.dart';
import '../utils/secure_storage.dart';

class ApiClient {
  static const String baseUrl = 'http://10.0.2.2:3000'; // Android emulator → localhost
  // Use your machine's local IP for physical device: 'http://192.168.x.x:3000'

  late final Dio _dio;
  late final Dio _refreshDio; // separate instance to avoid interceptor loop

  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ));

    // Separate Dio for token refresh (no interceptors)
    _refreshDio = Dio(BaseOptions(baseUrl: baseUrl));

    _dio.interceptors.add(_AuthInterceptor(_refreshDio));

    // Log in debug mode
    assert(() {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => print('[API] $obj'),
      ));
      return true;
    }());
  }

  Dio get dio => _dio;
}

class _AuthInterceptor extends Interceptor {
  final Dio refreshDio;
  _AuthInterceptor(this.refreshDio);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await SecureStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      // Try refreshing the token
      final refreshToken = await SecureStorage.getRefreshToken();
      if (refreshToken != null) {
        try {
          final response = await refreshDio.post('/auth/refresh', data: {
            'refreshToken': refreshToken,
          });
          final newAccessToken = response.data['accessToken'] as String;
          await SecureStorage.saveAccessToken(newAccessToken);

          // Retry original request with new token
          err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
          final retryResponse = await refreshDio.fetch(err.requestOptions);
          return handler.resolve(retryResponse);
        } catch (_) {
          // Refresh failed — clear tokens (force re-login)
          await SecureStorage.clearAll();
        }
      }
    }
    handler.next(err);
  }
}
