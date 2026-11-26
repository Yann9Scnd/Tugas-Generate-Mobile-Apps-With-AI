import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/core/utils/currency_formatter.dart';
import 'package:flutter_app/app/shared/widgets/quantity_selector.dart';
import 'package:flutter_app/app/shared/widgets/section_header.dart';
import '../controllers/product_detail_controller.dart';
import '../widgets/product_card.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import '../../cart/controllers/cart_controller.dart';
import 'package:flutter_app/app/routes/app_routes.dart';

class ProductDetailView extends GetView<ProductDetailController> {
  const ProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlistController = Get.find<WishlistController>();
    final cartController = Get.find<CartController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          // Cart with badge
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => Get.toNamed(AppRoutes.cart),
              ),
              Obx(() {
                final count = cartController.badgeCount;
                if (count == 0) return const SizedBox.shrink();
                return Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '$count',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary)),
          );
        }

        final p = controller.product.value;
        if (p == null) {
          return const Center(child: Text('Produk tidak ditemukan.'));
        }

        final isOutOfStock = controller.currentStock <= 0;

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main Image
                    SizedBox(
                      height: 320,
                      width: double.infinity,
                      child: CachedNetworkImage(
                        imageUrl: p.images.isNotEmpty
                            ? p.images[controller.selectedImageIndex.value.clamp(0, p.images.length - 1)].url
                            : p.thumbnailUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: AppColors.surface),
                        errorWidget: (_, __, ___) => Container(color: AppColors.surface),
                      ),
                    ),

                    // Thumbnails Carousel (if multiple images)
                    if (p.images.length > 1) ...[
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        height: 60,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                          itemCount: p.images.length,
                          itemBuilder: (context, idx) {
                            return Obx(
                              () => GestureDetector(
                                onTap: () => controller.selectedImageIndex.value = idx,
                                child: Container(
                                  width: 60,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: controller.selectedImageIndex.value == idx
                                          ? AppColors.primary
                                          : AppColors.border,
                                      width: 2,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: CachedNetworkImage(
                                    imageUrl: p.images[idx].url,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],

                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Price & Badges
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                CurrencyFormatter.format(controller.currentPrice),
                                style: AppTextStyles.priceLarge.copyWith(fontSize: 24),
                              ),
                              if (p.hasDiscount) ...[
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  CurrencyFormatter.format(p.price),
                                  style: AppTextStyles.strikethrough.copyWith(fontSize: 14),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.errorLight,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '-${p.computedDiscountPercent}%',
                                    style: const TextStyle(
                                      color: AppColors.error,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),

                          // Product Name
                          Text(p.name, style: AppTextStyles.h2),
                          const SizedBox(height: AppSpacing.sm),

                          // Rating, Review, Stock status
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: AppColors.warning, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                p.ratingAvg.toStringAsFixed(1),
                                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(width: 4),
                              Text('(${p.reviewCount} ulasan)', style: AppTextStyles.caption),
                              const Spacer(),
                              // Stock Status badge
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isOutOfStock
                                      ? AppColors.errorLight
                                      : controller.currentStock <= 5
                                          ? AppColors.warningLight
                                          : AppColors.successLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  isOutOfStock
                                      ? 'Stok Habis'
                                      : controller.currentStock <= 5
                                          ? 'Sisa ${controller.currentStock}!'
                                          : 'Tersedia (${controller.currentStock})',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isOutOfStock
                                        ? AppColors.error
                                        : controller.currentStock <= 5
                                            ? AppColors.warning
                                            : AppColors.success,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: AppSpacing.lg),
                          const Divider(),
                          const SizedBox(height: AppSpacing.sm),

                          // Variants Selector (if any)
                          if (p.variants.isNotEmpty) ...[
                            const Text('Pilihan Varian', style: AppTextStyles.h3),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: 8,
                              children: p.variants.map((v) {
                                final isSelected = controller.selectedVariant.value?.id == v.id;
                                return ChoiceChip(
                                  label: Text(v.name),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    if (selected) controller.selectVariant(v);
                                  },
                                  selectedColor: AppColors.primaryLight,
                                  backgroundColor: AppColors.surface,
                                  labelStyle: TextStyle(
                                    color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],

                          // Quantity Selector
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Jumlah Pembelian', style: AppTextStyles.h3),
                              QuantitySelector(
                                quantity: controller.quantity.value,
                                maxStock: controller.maxAllowedQuantity,
                                onChanged: controller.setQuantity,
                              ),
                            ],
                          ),

                          const SizedBox(height: AppSpacing.lg),
                          const Divider(),
                          const SizedBox(height: AppSpacing.sm),

                          // Description Expandable
                          const Text('Deskripsi Produk', style: AppTextStyles.h3),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            p.description,
                            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, height: 1.5),
                            maxLines: controller.isDescriptionExpanded.value ? null : 3,
                          ),
                          GestureDetector(
                            onTap: () => controller.isDescriptionExpanded.toggle(),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                controller.isDescriptionExpanded.value ? 'Tutup Deskripsi' : 'Baca Selengkapnya',
                                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13),
                              ),
                            ),
                          ),

                          const SizedBox(height: AppSpacing.lg),
                          const Divider(),
                          const SizedBox(height: AppSpacing.sm),

                          // Related Products
                          if (controller.relatedProducts.isNotEmpty) ...[
                            const SectionHeader(title: 'Produk Terkait'),
                            const SizedBox(height: AppSpacing.md),
                            SizedBox(
                              height: 180,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: controller.relatedProducts.length,
                                separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.gridSpacing),
                                itemBuilder: (context, idx) {
                                  return ProductCard(
                                    product: controller.relatedProducts[idx],
                                    layout: ProductCardLayout.compact,
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sticky Bottom Bar with Wishlist, Add to Cart, Buy Now
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: AppSpacing.shadowLevel2,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    // Wishlist icon button
                    Obx(() {
                      final isWish = wishlistController.isWishlisted(p.id);
                      return InkWell(
                        onTap: controller.toggleWishlist,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            isWish ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: isWish ? AppColors.error : AppColors.textSecondary,
                          ),
                        ),
                      );
                    }),
                    const SizedBox(width: 8),

                    // Add to Cart
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isOutOfStock ? null : controller.addToCart,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          side: const BorderSide(color: AppColors.primary, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.buttonRadius)),
                        ),
                        child: const Text('Keranjang', style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Buy Now
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isOutOfStock ? null : controller.buyNow,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.buttonRadius)),
                        ),
                        child: const Text('Beli Sekarang', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
