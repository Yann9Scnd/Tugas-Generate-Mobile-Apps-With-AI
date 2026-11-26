import 'package:get/get.dart';
import 'package:flutter_app/app/data/models/category_model.dart';
import 'package:flutter_app/app/data/providers/mock_data_provider.dart';

class CategoryController extends GetxController {
  final MockDataProvider _provider = MockDataProvider();

  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  Future<void> loadCategories() async {
    isLoading.value = true;
    try {
      final list = await _provider.getCategories();
      categories.assignAll(list);
    } finally {
      isLoading.value = false;
    }
  }
}
