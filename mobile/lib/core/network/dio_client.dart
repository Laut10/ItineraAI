import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../errors/app_exception.dart';
import 'auth_interceptor.dart';

class DioClient {
  DioClient._();
  static final DioClient instance = DioClient._();

  late final Dio _dio;

  Dio get dio => _dio;

  void init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    _dio.interceptors.add(AuthInterceptor(_dio));
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    final response = await _safeCall(
      () => _dio.get(path, queryParameters: queryParameters),
    );
    return fromJson != null ? fromJson(response.data['data']) : response.data['data'] as T;
  }

  Future<T> post<T>(
    String path, {
    dynamic data,
    T Function(dynamic)? fromJson,
  }) async {
    final response = await _safeCall(() => _dio.post(path, data: data));
    return fromJson != null ? fromJson(response.data['data']) : response.data['data'] as T;
  }

  Future<T> patch<T>(
    String path, {
    dynamic data,
    T Function(dynamic)? fromJson,
  }) async {
    final response = await _safeCall(() => _dio.patch(path, data: data));
    return fromJson != null ? fromJson(response.data['data']) : response.data['data'] as T;
  }

  Future<void> delete(String path) async {
    await _safeCall(() => _dio.delete(path));
  }

  Future<Response> _safeCall(Future<Response> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error!;
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException();
      }
      final statusCode = e.response?.statusCode;
      final message = (e.response?.data as Map<String, dynamic>?)?['message']
              ?.toString() ??
          'Something went wrong';
      if (statusCode == 401) {
        throw UnauthorizedException(message);
      } else if (statusCode == 404) {
        throw NotFoundException(message);
      } else if (statusCode != null && statusCode >= 500) {
        throw ServerException(message);
      } else {
        throw AppException(message, statusCode: statusCode);
      }
    }
  }
}
