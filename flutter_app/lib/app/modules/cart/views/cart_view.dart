import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/core/utils/currency_formatter.dart';
import 'package:flutter_app/app/shared/widgets/app_button.dart';
import 'package:flutter_app/app/shared/widgets/empty_state.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import '../controllers/cart_controller.dart';
import '../widgets/cart_item_tile.dart';

class CartView extends GetView<CartController> {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Keranjang Belanja'),
      ),
      body: Obx(() {
        if (controller.items.isEmpty) {
          return EmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'Keranjang Masih Kosong',
            message: 'Ayo mulai temukan barang-barang impianmu dan masukkan ke keranjang!',
            buttonText: 'Mulai Belanja',
            onButtonPressed: () => Get.offNamed(AppRoutes.mainShell),
          );
        }

        return Column(
          children: [
            // Select All Row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: 8),
              color: Colors.white,
              child: Row(
                children: [
                  Checkbox(
                    value: controller.isAllSelected,
                    activeColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    onChanged: (val) => controller.toggleSelectAll(val ?? false),
                  ),
                  const Text('Pilih Semua Produk', style: AppTextStyles.bodyMedium),
                  const Spacer(),
                  Text(
                    '${controller.selectedCount} dipilih',
                    style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const Divider(),

            // Items List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                itemCount: controller.items.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, idx) {
                  final item = controller.items[idx];
                  return CartItemTile(
                    item: item,
                    onSelectChanged: (val) => controller.toggleSelection(item.id, val ?? false),
                    onQuantityChanged: (newQty) => controller.updateQuantity(item.id, newQty),
                    onDelete: () => controller.removeItem(item.id),
                  );
                },
              ),
            ),

            // Free Shipping Info Banner (Assumption A-16: threshold 250k)
            Obx(() {
              final subtotalAfterDiscount = controller.subtotal - controller.totalDiscount;
              final isFreeShipping = subtotalAfterDiscount >= 250000;
              final diff = 250000 - subtotalAfterDiscount;

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: 8),
                color: isFreeShipping ? AppColors.successLight : AppColors.primaryLight,
                child: Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 18,
                      color: isFreeShipping ? AppColors.success : AppColors.primaryDark,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isFreeShipping
                            ? 'Selamat! Belanjaan Anda memenuhi syarat Gratis Ongkir.'
                            : 'Tambah ${CurrencyFormatter.format(diff)} lagi untuk dapatkan Gratis Ongkir!',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isFreeShipping ? AppColors.success : AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            // Sticky Bottom Summary & Checkout
            Container(
              padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: AppSpacing.shadowLevel2,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Pembayaran', style: AppTextStyles.bodyMedium),
                        Obx(
                          () => Text(
                            CurrencyFormatter.format(controller.total),
                            style: AppTextStyles.priceLarge.copyWith(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Obx(
                      () => AppButton(
                        text: 'Lanjut ke Checkout (${controller.selectedCount})',
                        onPressed: controller.selectedCount == 0
                            ? null
                            : () => Get.toNamed(AppRoutes.checkout),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
