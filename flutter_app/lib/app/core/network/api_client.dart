import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../exceptions/app_exception.dart';
import '../services/storage_service.dart';

class ApiClient {
  final Dio dio;
  final StorageService storageService;

  ApiClient({required this.storageService, Dio? customDio})
      : dio = customDio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                connectTimeout: ApiConstants.connectTimeout,
                receiveTimeout: ApiConstants.receiveTimeout,
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            ) {
    _setupInterceptors();
  }

  void _setupInterceptors() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await storageService.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          final appException = _handleDioError(e);
          return handler.reject(
            DioException(
              requestOptions: e.requestOptions,
              error: appException,
              response: e.response,
              type: e.type,
            ),
          );
        },
      ),
    );
  }

  AppException _handleDioError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return AppException(
        message: 'Koneksi gagal atau waktu habis.',
        type: AppExceptionType.network,
      );
    }

    final response = error.response;
    if (response != null) {
      final statusCode = response.statusCode;
      final data = response.data;
      String message = 'Terjadi kesalahan.';
      String? code;
      Map<String, List<String>>? fields;

      if (data is Map<String, dynamic> && data['error'] != null) {
        final errObj = data['error'];
        message = errObj['message'] ?? message;
        code = errObj['code'];
        if (errObj['fields'] is Map) {
          fields = (errObj['fields'] as Map).map(
            (key, value) => MapEntry(
              key.toString(),
              (value as List).map((e) => e.toString()).toList(),
            ),
          );
        }
      }

      switch (statusCode) {
        case 401:
          return AppException(
            message: message,
            code: code,
            statusCode: statusCode,
            type: AppExceptionType.unauthenticated,
          );
        case 403:
          return AppException(
            message: message,
            code: code,
            statusCode: statusCode,
            type: AppExceptionType.forbidden,
          );
        case 404:
          return AppException(
            message: message,
            code: code,
            statusCode: statusCode,
            type: AppExceptionType.notFound,
          );
        case 409:
          final type = code == 'PRICE_CHANGED'
              ? AppExceptionType.priceChanged
              : AppExceptionType.outOfStock;
          return AppException(
            message: message,
            code: code,
            statusCode: statusCode,
            type: type,
          );
        case 422:
          return AppException(
            message: message,
            code: code,
            statusCode: statusCode,
            type: AppExceptionType.validationError,
            validationFields: fields,
          );
        case 429:
          return AppException(
            message: message,
            code: code,
            statusCode: statusCode,
            type: AppExceptionType.rateLimited,
          );
        default:
          return AppException(
            message: message,
            code: code,
            statusCode: statusCode,
            type: AppExceptionType.internalError,
          );
      }
    }

    return AppException(
      message: error.message ?? 'Kesalahan tidak diketahui.',
      type: AppExceptionType.unknown,
    );
  }
}
