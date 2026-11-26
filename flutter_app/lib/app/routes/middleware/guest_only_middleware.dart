import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/core/services/auth_service.dart';
import '../app_routes.dart';

class GuestOnlyMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final authService = Get.find<AuthService>();
    if (authService.isLoggedIn.value) {
      return const RouteSettings(name: AppRoutes.mainShell);
    }
    return null;
  }
}
