import 'package:get/get.dart';
import 'package:flutter_app/app/data/models/cart_item_model.dart';
import 'package:flutter_app/app/data/models/product_model.dart';
import 'package:flutter_app/app/data/models/coupon_model.dart';
import 'package:flutter_app/app/data/providers/mock_data_provider.dart';

class CartController extends GetxService {
  final MockDataProvider _provider = MockDataProvider();

  final RxList<CartItemModel> items = <CartItemModel>[].obs;
  final RxBool isLoading = false.obs;
  final Rxn<CouponModel> appliedCoupon = Rxn<CouponModel>();

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  void loadCart() {
    items.assignAll(_provider.getCartItems());
  }

  // --- Computed properties (Reactive Getters) ---
  int get badgeCount => items.fold(0, (sum, item) => sum + item.quantity);

  int get selectedCount => items.where((item) => item.isSelected).length;

  bool get isAllSelected => items.isNotEmpty && items.every((item) => item.isSelected);

  int get subtotal {
    return items
        .where((item) => item.isSelected)
        .fold(0, (sum, item) => sum + (item.product.price * item.quantity));
  }

  int get itemDiscount {
    return items.where((item) => item.isSelected).fold(0, (sum, item) {
      if (item.product.hasDiscount) {
        return sum + ((item.product.price - item.product.effectivePrice) * item.quantity);
      }
      return sum;
    });
  }

  int get couponDiscount {
    if (appliedCoupon.value == null) return 0;
    return appliedCoupon.value!.calculateDiscount(subtotal - itemDiscount);
  }

  int get totalDiscount => itemDiscount + couponDiscount;

  // Free shipping threshold >= Rp 250.000 (Assumption A-16)
  int get estimatedShipping {
    if (selectedCount == 0) return 0;
    final discountedSubtotal = subtotal - totalDiscount;
    if (discountedSubtotal >= 250000) return 0;
    return 15000;
  }

  int get total {
    final t = (subtotal - totalDiscount) + estimatedShipping;
    return t < 0 ? 0 : t;
  }

  // --- Actions ---
  Future<void> addItem(ProductModel product, {ProductVariantModel? variant, int quantity = 1}) async {
    await _provider.addToCart(product, variant: variant, quantity: quantity);
    loadCart();
    Get.snackbar(
      'Berhasil Ditambahkan',
      '${product.name} telah masuk ke keranjang belanja',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> updateQuantity(String itemId, int qty) async {
    // Optimistic update
    final index = items.indexWhere((i) => i.id == itemId);
    if (index >= 0) {
      if (qty <= 0) {
        items.removeAt(index);
      } else {
        items[index] = items[index].copyWith(quantity: qty);
      }
    }
    await _provider.updateCartQuantity(itemId, qty);
  }

  Future<void> toggleSelection(String itemId, bool isSelected) async {
    final index = items.indexWhere((i) => i.id == itemId);
    if (index >= 0) {
      items[index] = items[index].copyWith(isSelected: isSelected);
      await _provider.toggleCartSelection(itemId, isSelected);
    }
  }

  void toggleSelectAll(bool selectAll) {
    for (int i = 0; i < items.length; i++) {
      items[i] = items[i].copyWith(isSelected: selectAll);
      _provider.toggleCartSelection(items[i].id, selectAll);
    }
  }

  Future<void> removeItem(String itemId) async {
    items.removeWhere((i) => i.id == itemId);
    await _provider.removeCartItem(itemId);
  }

  void applyCoupon(CouponModel coupon) {
    appliedCoupon.value = coupon;
  }

  void removeCoupon() {
    appliedCoupon.value = null;
  }
}
