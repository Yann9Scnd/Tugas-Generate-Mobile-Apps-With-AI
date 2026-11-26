enum AppExceptionType {
  network,
  unauthenticated,
  forbidden,
  notFound,
  outOfStock,
  priceChanged,
  validationError,
  rateLimited,
  internalError,
  unknown,
}

class AppException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;
  final AppExceptionType type;
  final Map<String, List<String>>? validationFields;

  AppException({
    required this.message,
    this.code,
    this.statusCode,
    this.type = AppExceptionType.unknown,
    this.validationFields,
  });

  @override
  String toString() => message;
}
