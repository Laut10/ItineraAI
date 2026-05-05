import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../errors/app_exception.dart';
import '../storage/secure_storage.dart';

class AuthInterceptor extends Interceptor {
  final Dio dio;

  AuthInterceptor(this.dio);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await SecureStorage.instance.getAccessToken();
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
      final refreshToken = await SecureStorage.instance.getRefreshToken();
      if (refreshToken == null) {
        await SecureStorage.instance.clear();
        handler.reject(DioException(
          requestOptions: err.requestOptions,
          error: const UnauthorizedException(),
        ));
        return;
      }

      try {
        final response = await dio.post(
          '${ApiConstants.baseUrl}${ApiConstants.refresh}',
          options: Options(headers: {'Authorization': 'Bearer $refreshToken'}),
        );

        final data = response.data['data'] as Map<String, dynamic>;
        await SecureStorage.instance.saveTokens(
          accessToken: data['accessToken'] as String,
          refreshToken: data['refreshToken'] as String,
        );

        // Retry original request with new token
        err.requestOptions.headers['Authorization'] =
            'Bearer ${data['accessToken']}';
        final retried = await dio.fetch(err.requestOptions);
        handler.resolve(retried);
      } catch (_) {
        await SecureStorage.instance.clear();
        handler.reject(DioException(
          requestOptions: err.requestOptions,
          error: const UnauthorizedException(),
        ));
      }
    } else {
      handler.next(err);
    }
  }
}
