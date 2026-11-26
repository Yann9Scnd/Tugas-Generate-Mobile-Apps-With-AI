import 'package:get/get.dart';
import 'package:flutter_app/app/core/services/auth_service.dart';
import 'package:flutter_app/app/core/services/storage_service.dart';
import 'package:flutter_app/app/routes/app_routes.dart';

class SplashController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final AuthService _authService = Get.find<AuthService>();

  @override
  void onInit() {
    super.onInit();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 1500));

    if (_storageService.isFirstLaunch) {
      Get.offAllNamed(AppRoutes.onboarding);
    } else if (_authService.isLoggedIn.value) {
      Get.offAllNamed(AppRoutes.mainShell);
    } else {
      Get.offAllNamed(AppRoutes.mainShell); // Guest can browse directly
    }
  }
}
