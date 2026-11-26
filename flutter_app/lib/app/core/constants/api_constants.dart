import 'package:flutter/foundation.dart';

class ApiConstants {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://localhost:8000/api';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  // Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refresh = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';
  static const String profile = '/auth/profile';

  static const String home = '/home';
  static const String products = '/products';
  static const String categories = '/categories';
  static const String vouchers = '/vouchers';
  static const String wishlist = '/wishlist';
  static const String cart = '/cart';
  static const String cartItems = '/cart/items';
  static const String cartMerge = '/cart/merge';
  static const String addresses = '/addresses';
  static const String shippingOptions = '/shipping/options';
  static const String couponsValidate = '/coupons/validate';
  static const String orders = '/orders';
  static const String mockPayment = '/payments/mock';
  static const String notifications = '/notifications';
}
