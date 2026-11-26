import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/core/services/storage_service.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import '../controllers/product_list_controller.dart';

class SearchController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final TextEditingController textController = TextEditingController();

  final RxList<String> searchHistory = <String>[].obs;
  final List<String> popularSearches = [
    'Sony Headphone',
    'iPhone 15',
    'Kemeja Oxford',
    'Air Purifier',
    'Sepatu Running',
    'Smartwatch',
  ];

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  void loadHistory() {
    searchHistory.assignAll(_storage.getSearchHistory());
  }

  void submitSearch(String query) async {
    if (query.trim().isEmpty) return;
    await _storage.saveSearchQuery(query.trim());
    loadHistory();

    Get.toNamed(
      AppRoutes.products,
      arguments: ProductListArgs(
        title: 'Hasil: "$query"',
        query: query.trim(),
      ),
    );
  }

  void clearHistory() async {
    await _storage.clearSearchHistory();
    searchHistory.clear();
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }
}
