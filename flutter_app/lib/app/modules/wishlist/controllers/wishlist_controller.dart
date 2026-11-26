import 'package:get/get.dart';
import 'package:flutter_app/app/data/models/product_model.dart';
import 'package:flutter_app/app/data/providers/mock_data_provider.dart';

class WishlistController extends GetxService {
  final MockDataProvider _provider = MockDataProvider();

  final RxSet<String> wishlistIds = <String>{}.obs;
  final RxList<ProductModel> wishlistProducts = <ProductModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadWishlist();
  }

  void loadWishlist() async {
    wishlistIds.assignAll(_provider.getWishlistIds());
    isLoading.value = true;
    try {
      final prods = await _provider.getWishlistProducts();
      wishlistProducts.assignAll(prods);
    } finally {
      isLoading.value = false;
    }
  }

  bool isWishlisted(String productId) {
    return wishlistIds.contains(productId);
  }

  Future<void> toggleWishlist(ProductModel product) async {
    final currentStatus = wishlistIds.contains(product.id);

    // Optimistic update
    if (currentStatus) {
      wishlistIds.remove(product.id);
      wishlistProducts.removeWhere((p) => p.id == product.id);
    } else {
      wishlistIds.add(product.id);
      wishlistProducts.add(product.copyWith(isWishlisted: true));
    }

    try {
      await _provider.toggleWishlist(product.id);
    } catch (e) {
      // Rollback on error
      if (currentStatus) {
        wishlistIds.add(product.id);
        wishlistProducts.add(product.copyWith(isWishlisted: true));
      } else {
        wishlistIds.remove(product.id);
        wishlistProducts.removeWhere((p) => p.id == product.id);
      }
      Get.snackbar('Gagal', 'Gagal memperbarui favorit. Silakan coba lagi.');
    }
  }
}
