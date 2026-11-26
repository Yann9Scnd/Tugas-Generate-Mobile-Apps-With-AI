import 'package:get/get.dart';
import 'package:flutter_app/app/data/models/product_model.dart';
import 'package:flutter_app/app/data/providers/mock_data_provider.dart';
import 'package:flutter_app/app/core/services/storage_service.dart';
import 'package:flutter_app/app/core/services/auth_service.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import '../../checkout/controllers/checkout_controller.dart';

class ProductDetailController extends GetxController {
  final MockDataProvider _provider = MockDataProvider();
  final StorageService _storage = Get.find<StorageService>();
  final AuthService _authService = Get.find<AuthService>();
  final CartController _cartController = Get.find<CartController>();
  final WishlistController _wishlistController = Get.find<WishlistController>();

  final Rxn<ProductModel> product = Rxn<ProductModel>();
  final Rxn<ProductVariantModel> selectedVariant = Rxn<ProductVariantModel>();
  final RxList<ProductModel> relatedProducts = <ProductModel>[].obs;

  final RxInt selectedImageIndex = 0.obs;
  final RxInt quantity = 1.obs;
  final RxBool isLoading = true.obs;
  final RxBool isDescriptionExpanded = false.obs;

  late String productId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is String) {
      productId = args;
    } else if (args is Map && args['productId'] != null) {
      productId = args['productId'];
    } else {
      productId = 'p_01';
    }
    loadProductDetail();
  }

  Future<void> loadProductDetail() async {
    isLoading.value = true;
    try {
      final p = await _provider.getProductById(productId);
      if (p != null) {
        product.value = p;
        if (p.variants.isNotEmpty) {
          selectedVariant.value = p.variants.first;
        }
        // Save to recently viewed
        _storage.addRecentlyViewed(p.id);

        // Load related
        final rel = await _provider.getRelatedProducts(p.categoryId, p.id);
        relatedProducts.assignAll(rel);
      }
    } finally {
      isLoading.value = false;
    }
  }

  void selectVariant(ProductVariantModel variant) {
    selectedVariant.value = variant;
    // reset quantity if exceeds variant stock
    if (quantity.value > variant.stock) {
      quantity.value = variant.stock > 0 ? 1 : 0;
    }
  }

  int get currentStock {
    if (selectedVariant.value != null) {
      return selectedVariant.value!.stock;
    }
    return product.value?.stock ?? 0;
  }

  int get maxAllowedQuantity {
    final stock = currentStock;
    return stock > 10 ? 10 : stock; // PRD Assumption A-12
  }

  int get currentPrice {
    if (selectedVariant.value?.priceOverride != null) {
      return selectedVariant.value!.priceOverride!;
    }
    return product.value?.effectivePrice ?? 0;
  }

  void setQuantity(int val) {
    if (val >= 1 && val <= maxAllowedQuantity) {
      quantity.value = val;
    }
  }

  void toggleWishlist() {
    if (product.value == null) return;
    if (!_authService.isLoggedIn.value) {
      _authService.promptGuestLogin();
      return;
    }
    _wishlistController.toggleWishlist(product.value!);
  }

  void addToCart() {
    if (product.value == null) return;
    if (currentStock <= 0) return;

    _cartController.addItem(
      product.value!,
      variant: selectedVariant.value,
      quantity: quantity.value,
    );
  }

  void buyNow() {
    if (product.value == null) return;
    if (currentStock <= 0) return;

    if (!_authService.isLoggedIn.value) {
      _authService.promptGuestLogin(returnRoute: AppRoutes.checkout);
      return;
    }

    // Direct Buy Now checkout flow
    Get.toNamed(
      AppRoutes.checkout,
      arguments: CheckoutArgs(
        isBuyNow: true,
        buyNowProduct: product.value!,
        buyNowVariant: selectedVariant.value,
        buyNowQuantity: quantity.value,
      ),
    );
  }
}
