import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/core/services/storage_service.dart';
import 'package:flutter_app/app/routes/app_routes.dart';

class OnboardingController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  final List<Map<String, String>> slides = [
    {
      'title': 'Temukan Jutaan Produk',
      'desc': 'Eksplorasi ribuan kategori pilihan dari berbagai produk berkualitas dengan harga terbaik.',
      'image': 'https://images.unsplash.com/photo-1472851294608-062f824d29cc?w=600',
    },
    {
      'title': 'Diskon & Flash Sale Harian',
      'desc': 'Nikmati promo menarik setiap hari, kupon diskon, dan gratis ongkir ke seluruh Indonesia.',
      'image': 'https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?w=600',
    },
    {
      'title': 'Lacak Pesanan Real-Time',
      'desc': 'Pantau status paket dan riwayat pesanan Anda dengan tenang dari genggaman.',
      'image': 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?w=600',
    },
  ];

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void next() {
    if (currentPage.value < slides.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      finishOnboarding();
    }
  }

  void finishOnboarding() async {
    await _storageService.setFirstLaunchCompleted();
    Get.offAllNamed(AppRoutes.mainShell);
  }

  void goToLogin() async {
    await _storageService.setFirstLaunchCompleted();
    Get.offAllNamed(AppRoutes.login);
  }

  void goToRegister() async {
    await _storageService.setFirstLaunchCompleted();
    Get.offAllNamed(AppRoutes.register);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
