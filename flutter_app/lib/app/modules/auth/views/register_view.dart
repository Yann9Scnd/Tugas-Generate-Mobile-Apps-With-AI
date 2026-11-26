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

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: controller.registerFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Buat Akun Baru', style: AppTextStyles.display),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Daftar untuk menikmati belanja mudah dan promo spesial.',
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

                // Full Name
                AppTextField(
                  label: 'Nama Lengkap',
                  hintText: 'Masukkan nama Anda',
                  controller: controller.nameController,
                  validator: (v) => Validators.required(v, 'Nama lengkap wajib diisi'),
                  prefixIcon: const Icon(Icons.person_outline_rounded, color: AppColors.textSecondary, size: 20),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Email
                AppTextField(
                  label: 'Email',
                  hintText: 'nama@email.com',
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  prefixIcon: const Icon(Icons.email_outlined, color: AppColors.textSecondary, size: 20),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Password
                PasswordField(
                  label: 'Password',
                  hintText: 'Minimal 8 karakter (huruf & angka)',
                  controller: controller.passwordController,
                  validator: Validators.password,
                ),
                const SizedBox(height: AppSpacing.lg),

                // Confirm Password
                PasswordField(
                  label: 'Konfirmasi Password',
                  hintText: 'Ulangi password Anda',
                  controller: controller.confirmPasswordController,
                  validator: (val) => Validators.confirmPassword(val, controller.passwordController.text),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Submit
                Obx(
                  () => AppButton(
                    text: 'Daftar Sekarang',
                    isLoading: controller.isLoading.value,
                    onPressed: controller.register,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Login Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Sudah punya akun? ', style: AppTextStyles.body),
                    GestureDetector(
                      onTap: () => Get.offNamed(AppRoutes.login, arguments: {
                        'returnRoute': controller.returnRoute,
                        'arguments': controller.returnArguments,
                      }),
                      child: Text(
                        'Masuk di sini',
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
