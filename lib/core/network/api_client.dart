import 'package:dio/dio.dart';
import 'package:joblogic_todo_app/core/constants/api_constants.dart';
import 'package:joblogic_todo_app/core/errors/exceptions.dart';

class ApiClient {
  late final Dio _dio;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectionTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print('REQUEST[${options.method}] => PATH: ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print(
            'RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}',
          );
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          print(
            'ERROR[${e.response?.statusCode}] => PATH: ${e.requestOptions.path}',
          );
          return handler.next(e);
        },
      ),
    );
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    int retryCount = 3,
  }) async {
    return _executeWithRetry(
      () => _dio.get<T>(path, queryParameters: queryParameters),
      retryCount,
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    int retryCount = 3,
  }) async {
    return _executeWithRetry(() => _dio.post<T>(path, data: data), retryCount);
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    int retryCount = 3,
  }) async {
    return _executeWithRetry(() => _dio.put<T>(path, data: data), retryCount);
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    int retryCount = 3,
  }) async {
    return _executeWithRetry(
      () => _dio.delete<T>(path, data: data),
      retryCount,
    );
  }

  Future<Response<T>> _executeWithRetry<T>(
    Future<Response<T>> Function() request,
    int retryCount,
  ) async {
    int attempts = 0;
    while (true) {
      try {
        attempts++;
        return await request();
      } on DioException catch (e) {
        if (attempts >= retryCount || !_shouldRetry(e)) {
          throw _handleDioError(e);
        }
        await Future.delayed(Duration(seconds: attempts * 2));
      }
    }
  }

  bool _shouldRetry(DioException e) {
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError ||
        (e.response?.statusCode != null && e.response!.statusCode! >= 500);
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return NetworkException(
          message: 'Connection failed. Please check your internet connection.',
        );
      case DioExceptionType.badResponse:
        return ServerException(
          message: e.response?.data?['message'] ?? 'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      case DioExceptionType.cancel:
        return ServerException(message: 'Request was cancelled');
      default:
        return ServerException(
          message: e.message ?? 'An unexpected error occurred',
        );
    }
  }
}
