import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/data/models/user_model.dart';
import 'package:flutter_app/app/data/providers/mock_data_provider.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import '../exceptions/app_exception.dart';
import '../network/api_service.dart';
import 'storage_service.dart';

class AuthService extends GetxService {
  final StorageService storageService;
  final MockDataProvider mockDataProvider = MockDataProvider();

  ApiService get _api => Get.find<ApiService>();

  AuthService({required this.storageService});

  final RxBool isLoggedIn = false.obs;
  final Rxn<UserModel> currentUser = Rxn<UserModel>();

  Future<AuthService> init() async {
    final token = await storageService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      isLoggedIn.value = true;
      currentUser.value = mockDataProvider.getCurrentUser();
    }
    return this;
  }

  Future<bool> login(String email, String password) async {
    try {
      final user = await _api.login(email, password);
      currentUser.value = user;
      mockDataProvider.setCurrentUser(user);
      isLoggedIn.value = true;
      return true;
    } on AppException catch (e) {
      if (e.type != AppExceptionType.network) rethrow;
    } catch (_) {}

    final user = await mockDataProvider.login(email, password);
    currentUser.value = user;
    isLoggedIn.value = true;
    await storageService.saveAccessToken('mock_access_token_123');
    await storageService.saveRefreshToken('mock_refresh_token_123');
    return true;
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      final user = await _api.register(name, email, password);
      currentUser.value = user;
      mockDataProvider.setCurrentUser(user);
      isLoggedIn.value = true;
      return true;
    } on AppException catch (e) {
      if (e.type != AppExceptionType.network) rethrow;
    } catch (_) {}

    final user = await mockDataProvider.register(name, email, password);
    currentUser.value = user;
    isLoggedIn.value = true;
    await storageService.saveAccessToken('mock_access_token_123');
    await storageService.saveRefreshToken('mock_refresh_token_123');
    return true;
  }

  Future<void> updateProfile({required String name, required String phone, String? avatarUrl}) async {
    final updated = await mockDataProvider.updateProfile(name, phone, avatarUrl);
    currentUser.value = updated;
  }

  Future<void> logout() async {
    await storageService.clearTokens();
    currentUser.value = null;
    isLoggedIn.value = false;
    Get.offAllNamed(AppRoutes.login);
  }

  /// Bottom sheet to prompt guest to log in
  void promptGuestLogin({String? returnRoute, dynamic arguments}) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.bottomSheetRadius)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Icon(Icons.lock_outline_rounded, size: 48, color: AppColors.primary),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Masuk untuk Melanjutkan',
              style: AppTextStyles.h2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Silakan masuk atau buat akun baru untuk menyimpan wishlist, keranjang, dan melakukan pembelian.',
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () {
                Get.back();
                Get.toNamed(
                  AppRoutes.login,
                  arguments: {'returnRoute': returnRoute, 'arguments': arguments},
                );
              },
              child: const Text('Masuk ke Akun'),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              onPressed: () {
                Get.back();
                Get.toNamed(
                  AppRoutes.register,
                  arguments: {'returnRoute': returnRoute, 'arguments': arguments},
                );
              },
              child: const Text('Daftar Akun Baru'),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}
