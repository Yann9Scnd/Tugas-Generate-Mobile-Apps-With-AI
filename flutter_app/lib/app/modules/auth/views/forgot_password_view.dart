import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/core/utils/validators.dart';
import 'package:flutter_app/app/shared/widgets/app_button.dart';
import 'package:flutter_app/app/shared/widgets/app_text_field.dart';
import '../controllers/auth_controller.dart';

class ForgotPasswordView extends GetView<AuthController> {
  const ForgotPasswordView({super.key});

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
            key: controller.forgotFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Lupa Password', style: AppTextStyles.display),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Masukkan email terdaftar Anda. Kami akan mengirimkan tautan untuk mengatur ulang password.',
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xl),

                AppTextField(
                  label: 'Email Terdaftar',
                  hintText: 'nama@email.com',
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  prefixIcon: const Icon(Icons.email_outlined, color: AppColors.textSecondary, size: 20),
                ),
                const SizedBox(height: AppSpacing.xl),

                Obx(
                  () => AppButton(
                    text: 'Kirim Instruksi Reset',
                    isLoading: controller.isLoading.value,
                    onPressed: controller.sendForgotPassword,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
