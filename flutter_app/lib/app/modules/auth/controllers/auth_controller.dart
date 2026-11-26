import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/core/services/auth_service.dart';
import 'package:flutter_app/app/routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> forgotFormKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  String? returnRoute;
  dynamic returnArguments;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      returnRoute = args['returnRoute'];
      returnArguments = args['arguments'];
    }
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      await _authService.login(emailController.text.trim(), passwordController.text);
      if (returnRoute != null && returnRoute!.isNotEmpty) {
        Get.offNamed(returnRoute!, arguments: returnArguments);
      } else {
        Get.offAllNamed(AppRoutes.mainShell);
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      await _authService.register(
        nameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
      );
      if (returnRoute != null && returnRoute!.isNotEmpty) {
        Get.offNamed(returnRoute!, arguments: returnArguments);
      } else {
        Get.offAllNamed(AppRoutes.mainShell);
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendForgotPassword() async {
    if (!forgotFormKey.currentState!.validate()) return;
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 600));
    isLoading.value = false;

    Get.defaultDialog(
      title: 'Tautan Terkirim',
      middleText: 'Jika email terdaftar, instruksi reset password telah dikirim ke alamat email Anda.',
      textConfirm: 'Masuk Kembali',
      confirmTextColor: Colors.white,
      buttonColor: const Color(0xFFFF7A00),
      onConfirm: () {
        Get.back();
        Get.offNamed(AppRoutes.login);
      },
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
