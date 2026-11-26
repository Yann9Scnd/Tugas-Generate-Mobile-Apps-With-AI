import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/core/services/auth_service.dart';
import '../app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final authService = Get.find<AuthService>();
    if (!authService.isLoggedIn.value) {
      return RouteSettings(
        name: AppRoutes.login,
        arguments: {'returnRoute': route, 'arguments': Get.arguments},
      );
    }
    return null;
  }
}
