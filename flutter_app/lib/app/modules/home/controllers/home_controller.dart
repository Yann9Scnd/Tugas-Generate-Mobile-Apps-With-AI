import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/data/models/product_model.dart';
import 'package:flutter_app/app/data/models/category_model.dart';
import 'package:flutter_app/app/data/providers/mock_data_provider.dart';
import 'package:flutter_app/app/core/services/storage_service.dart';

class HomeController extends GetxController {
  final MockDataProvider _provider = MockDataProvider();
  final StorageService _storage = Get.find<StorageService>();

  final PageController bannerPageController = PageController();
  final RxInt bannerIndex = 0.obs;
  Timer? _bannerTimer;

  // Flash sale countdown timer (PRD Section 8.3 & 11.4)
  final RxInt flashSaleSeconds = (4 * 3600 + 25 * 60 + 12).obs; // 04:25:12
  Timer? _countdownTimer;

  final RxList<Map<String, dynamic>> banners = <Map<String, dynamic>>[].obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<ProductModel> flashSaleProducts = <ProductModel>[].obs;
  final RxList<ProductModel> recommendedProducts = <ProductModel>[].obs;
  final RxList<ProductModel> bestSellingProducts = <ProductModel>[].obs;
  final RxList<ProductModel> recentlyViewedProducts = <ProductModel>[].obs;

  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadHomeData();
    _startCountdown();
  }

  Future<void> loadHomeData() async {
    isLoading.value = true;
    try {
      final b = await _provider.getBanners();
      banners.assignAll(b);

      final cats = await _provider.getCategories();
      categories.assignAll(cats);

      final prods = await _provider.getProducts();
      flashSaleProducts.assignAll(prods.where((p) => p.hasDiscount).take(6).toList());
      recommendedProducts.assignAll(prods.where((p) => p.isFeatured).toList());
      bestSellingProducts.assignAll(prods.reversed.take(6).toList());

      // Load recently viewed
      loadRecentlyViewed();

      _startBannerAutoSlide();
    } finally {
      isLoading.value = false;
    }
  }

  void loadRecentlyViewed() async {
    final ids = _storage.getRecentlyViewedIds();
    final list = <ProductModel>[];
    for (var id in ids.take(6)) {
      final p = await _provider.getProductById(id);
      if (p != null) list.add(p);
    }
    recentlyViewedProducts.assignAll(list);
  }

  void _startBannerAutoSlide() {
    _bannerTimer?.cancel();
    if (banners.isNotEmpty) {
      _bannerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (bannerPageController.hasClients) {
          final next = (bannerIndex.value + 1) % banners.length;
          bannerPageController.animateToPage(
            next,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (flashSaleSeconds.value > 0) {
        flashSaleSeconds.value--;
      }
    });
  }

  String get countdownString {
    final hours = (flashSaleSeconds.value ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((flashSaleSeconds.value % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (flashSaleSeconds.value % 60).toString().padLeft(2, '0');
    return '$hours : $minutes : $seconds';
  }

  @override
  void onClose() {
    bannerPageController.dispose();
    _bannerTimer?.cancel();
    _countdownTimer?.cancel();
    super.onClose();
  }
}
