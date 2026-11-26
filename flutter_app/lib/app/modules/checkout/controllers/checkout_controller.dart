import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/data/models/address_model.dart';
import 'package:flutter_app/app/data/models/coupon_model.dart';
import 'package:flutter_app/app/data/models/cart_item_model.dart';
import 'package:flutter_app/app/data/models/product_model.dart';
import 'package:flutter_app/app/data/models/order_model.dart';
import 'package:flutter_app/app/data/providers/mock_data_provider.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import '../../cart/controllers/cart_controller.dart';

class CheckoutArgs {
  final bool isBuyNow;
  final ProductModel? buyNowProduct;
  final ProductVariantModel? buyNowVariant;
  final int buyNowQuantity;

  CheckoutArgs({
    this.isBuyNow = false,
    this.buyNowProduct,
    this.buyNowVariant,
    this.buyNowQuantity = 1,
  });
}

class CheckoutController extends GetxController {
  final MockDataProvider _provider = MockDataProvider();
  final CartController _cartController = Get.find<CartController>();

  final RxInt currentStep = 0.obs; // 0: Shipping, 1: Payment, 2: Review

  final RxList<AddressModel> addresses = <AddressModel>[].obs;
  final Rxn<AddressModel> selectedAddress = Rxn<AddressModel>();

  final RxList<ShippingOptionModel> shippingOptions = <ShippingOptionModel>[].obs;
  final Rxn<ShippingOptionModel> selectedShipping = Rxn<ShippingOptionModel>();

  final RxString selectedPaymentMethod = 'BCA Virtual Account'.obs;
  final List<String> paymentMethods = [
    'BCA Virtual Account',
    'Mandiri Virtual Account',
    'OrenjiPay / E-Wallet',
    'Kartu Kredit / Debit',
    'Cash On Delivery (COD)',
  ];

  final TextEditingController voucherController = TextEditingController();
  final Rxn<CouponModel> appliedCoupon = Rxn<CouponModel>();
  final RxString couponError = ''.obs;

  final RxList<CartItemModel> checkoutItems = <CartItemModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;

  bool isBuyNow = false;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is CheckoutArgs && args.isBuyNow && args.buyNowProduct != null) {
      isBuyNow = true;
      checkoutItems.assignAll([
        CartItemModel(
          id: 'buy_now_item',
          productId: args.buyNowProduct!.id,
          variantId: args.buyNowVariant?.id,
          quantity: args.buyNowQuantity,
          product: args.buyNowProduct!,
          variant: args.buyNowVariant,
        ),
      ]);
    } else {
      // Normal Cart checkout: only selected items
      checkoutItems.assignAll(
        _cartController.items.where((i) => i.isSelected).toList(),
      );
    }

    loadInitialData();
  }

  Future<void> loadInitialData() async {
    isLoading.value = true;
    try {
      final addrList = await _provider.getAddresses();
      addresses.assignAll(addrList);
      if (addresses.isNotEmpty) {
        selectedAddress.value = addresses.firstWhere(
          (a) => a.isDefault,
          orElse: () => addresses.first,
        );
      }

      final ships = await _provider.getShippingOptions();
      shippingOptions.assignAll(ships);
      if (shippingOptions.isNotEmpty) {
        selectedShipping.value = shippingOptions.first;
      }
    } finally {
      isLoading.value = false;
    }
  }

  // Cost Computations
  int get subtotal {
    return checkoutItems.fold(
      0,
      (sum, item) => sum + (item.unitPrice * item.quantity),
    );
  }

  int get voucherDiscount {
    if (appliedCoupon.value == null) return 0;
    return appliedCoupon.value!.calculateDiscount(subtotal);
  }

  int get shippingCost {
    if (selectedShipping.value == null) return 0;
    // Free shipping threshold >= Rp 250.000
    if (subtotal - voucherDiscount >= 250000) return 0;
    return selectedShipping.value!.cost;
  }

  int get total {
    final t = (subtotal - voucherDiscount) + shippingCost;
    return t < 0 ? 0 : t;
  }

  Future<void> applyVoucher() async {
    final code = voucherController.text.trim();
    if (code.isEmpty) return;
    couponError.value = '';

    try {
      final coupon = await _provider.validateCoupon(code, subtotal);
      appliedCoupon.value = coupon;
      Get.snackbar('Kupon Berhasil Dipakai', 'Potongan harga telah diterapkan');
    } catch (e) {
      couponError.value = e.toString().replaceFirst('Exception: ', '');
    }
  }

  void removeVoucher() {
    appliedCoupon.value = null;
    voucherController.clear();
    couponError.value = '';
  }

  void nextStep() {
    if (currentStep.value == 0) {
      if (selectedAddress.value == null) {
        Get.snackbar('Peringatan', 'Silakan pilih alamat pengiriman.');
        return;
      }
      if (selectedShipping.value == null) {
        Get.snackbar('Peringatan', 'Silakan pilih metode pengiriman.');
        return;
      }
    }
    if (currentStep.value < 2) {
      currentStep.value++;
    }
  }

  void prevStep() {
    if (currentStep.value > 0) {
      currentStep.value--;
    }
  }

  Future<void> createOrder() async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;

    try {
      final order = await _provider.createOrder(
        address: selectedAddress.value!,
        shipping: selectedShipping.value!,
        paymentMethod: selectedPaymentMethod.value,
        items: checkoutItems,
        coupon: appliedCoupon.value,
      );

      // Reload cart if it wasn't a Buy Now
      if (!isBuyNow) {
        _cartController.loadCart();
      }

      // Show mock payment simulation
      _showMockPaymentSheet(order);
    } catch (e) {
      Get.snackbar('Gagal Membuat Pesanan', e.toString());
    } finally {
      isSubmitting.value = false;
    }
  }

  void _showMockPaymentSheet(OrderModel order) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.payment_rounded, size: 48, color: Color(0xFFFF7A00)),
            const SizedBox(height: 12),
            const Text(
              'Simulasi Pembayaran (Mock Payment)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'No. Pesanan: ${order.orderNumber}\nMetode: ${order.paymentMethod}',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () async {
                Get.back();
                await _provider.processMockPayment(order.id, simulateSuccess: true);
                Get.offAllNamed(AppRoutes.orderConfirmation, arguments: order);
              },
              child: const Text('Simulasi Bayar Sukses', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFDC2626),
                side: const BorderSide(color: Color(0xFFDC2626)),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () async {
                Get.back();
                await _provider.processMockPayment(order.id, simulateSuccess: false);
                Get.snackbar('Pembayaran Gagal', 'Simulasi pembayaran gagal. Status pesanan tetap Menunggu Pembayaran.');
                Get.offAllNamed(AppRoutes.orders);
              },
              child: const Text('Simulasi Bayar Gagal'),
            ),
          ],
        ),
      ),
      isDismissible: false,
      enableDrag: false,
    );
  }

  @override
  void onClose() {
    voucherController.dispose();
    super.onClose();
  }
}
