import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/core/utils/validators.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import 'package:flutter_app/app/shared/widgets/app_button.dart';
import 'package:flutter_app/app/shared/widgets/app_text_field.dart';
import '../controllers/auth_controller.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => Get.offAllNamed(AppRoutes.mainShell),
            child: const Text('Tamu', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: controller.loginFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                // Logo Icon
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.shopping_bag_rounded, size: 28, color: AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text('Selamat Datang!', style: AppTextStyles.display),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Masuk untuk melanjutkan belanja Anda di Orenji.',
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Error Message banner
                Obx(
                  () => controller.errorMessage.value.isNotEmpty
                      ? Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: AppColors.errorLight,
                            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  controller.errorMessage.value,
                                  style: AppTextStyles.captionBold.copyWith(color: AppColors.error),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                // Email Field
                AppTextField(
                  label: 'Email',
                  hintText: 'nama@email.com',
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  prefixIcon: const Icon(Icons.email_outlined, color: AppColors.textSecondary, size: 20),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Password Field
                PasswordField(
                  label: 'Password',
                  hintText: 'Masukkan password Anda',
                  controller: controller.passwordController,
                  validator: Validators.password,
                ),
                const SizedBox(height: AppSpacing.sm),

                // Forgot Password link
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Get.toNamed(AppRoutes.forgotPassword),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    child: const Text('Lupa Password?', style: TextStyle(color: AppColors.primaryDark, fontSize: 13)),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Submit Button
                Obx(
                  () => AppButton(
                    text: 'Masuk Sekarang',
                    isLoading: controller.isLoading.value,
                    onPressed: controller.login,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Register Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Belum punya akun? ', style: AppTextStyles.body),
                    GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.register, arguments: {
                        'returnRoute': controller.returnRoute,
                        'arguments': controller.returnArguments,
                      }),
                      child: Text(
                        'Daftar Akun',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
