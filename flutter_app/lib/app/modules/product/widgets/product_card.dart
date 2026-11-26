import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/core/utils/currency_formatter.dart';
import 'package:flutter_app/app/data/models/product_model.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import '../../cart/controllers/cart_controller.dart';
import 'package:flutter_app/app/core/services/auth_service.dart';

enum ProductCardLayout { grid, list, compact }

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final ProductCardLayout layout;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.layout = ProductCardLayout.grid,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    switch (layout) {
      case ProductCardLayout.grid:
        return _buildGridCard(context);
      case ProductCardLayout.list:
        return _buildListCard(context);
      case ProductCardLayout.compact:
        return _buildCompactCard(context);
    }
  }

  Widget _buildGridCard(BuildContext context) {
    final wishlistController = Get.find<WishlistController>();
    final cartController = Get.find<CartController>();
    final authService = Get.find<AuthService>();
    final isOutOfStock = product.stockStatus == StockStatus.outOfStock;

    return GestureDetector(
      onTap: onTap ?? () => Get.toNamed(AppRoutes.productDetail, arguments: product.id),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          boxShadow: AppSpacing.shadowLevel1,
          border: Border.all(color: AppColors.border, width: 0.8),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area with AspectRatio 1:1 and floating actions
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: product.thumbnailUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: AppColors.surface),
                    errorWidget: (_, __, ___) => Container(
                      color: AppColors.surface,
                      child: const Icon(Icons.image_not_supported_outlined, color: AppColors.textMuted),
                    ),
                  ),

                  // Out of stock overlay
                  if (isOutOfStock)
                    Container(
                      color: Colors.black.withOpacity(0.55),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'HABIS',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Discount Badge
                  if (product.hasDiscount && !isOutOfStock)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '-${product.computedDiscountPercent}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                  // Wishlist heart button (synced via Obx)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Obx(() {
                      final isWish = wishlistController.isWishlisted(product.id);
                      return GestureDetector(
                        onTap: () {
                          if (!authService.isLoggedIn.value) {
                            authService.promptGuestLogin();
                          } else {
                            wishlistController.toggleWishlist(product);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                            boxShadow: const [
                              BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 2)),
                            ],
                          ),
                          child: Icon(
                            isWish ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 16,
                            color: isWish ? AppColors.error : AppColors.textSecondary,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            // Product Details area
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category tag
                        if (product.categoryName != null)
                          Text(
                            product.categoryName!,
                            style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontSize: 10),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        const SizedBox(height: 2),
                        // Product Name
                        Text(
                          product.name,
                          style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, height: 1.25),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        // Rating & Reviews
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, size: 14, color: AppColors.warning),
                            const SizedBox(width: 2),
                            Text(
                              product.ratingAvg.toStringAsFixed(1),
                              style: AppTextStyles.captionBold.copyWith(fontSize: 11),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '(${product.reviewCount})',
                              style: AppTextStyles.caption.copyWith(fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Price & Cart Button
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (product.hasDiscount)
                                Text(
                                  CurrencyFormatter.format(product.price),
                                  style: AppTextStyles.strikethrough.copyWith(fontSize: 10),
                                ),
                              Text(
                                CurrencyFormatter.format(product.effectivePrice),
                                style: AppTextStyles.price.copyWith(fontSize: 13),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // Quick Add Button
                        GestureDetector(
                          onTap: isOutOfStock
                              ? null
                              : () {
                                  cartController.addItem(product);
                                },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: isOutOfStock ? AppColors.surface : AppColors.primary,
                              borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
                              border: isOutOfStock ? Border.all(color: AppColors.border) : null,
                            ),
                            child: Icon(
                              Icons.add_shopping_cart_rounded,
                              size: 14,
                              color: isOutOfStock ? AppColors.textMuted : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListCard(BuildContext context) {
    final wishlistController = Get.find<WishlistController>();
    final cartController = Get.find<CartController>();
    final authService = Get.find<AuthService>();
    final isOutOfStock = product.stockStatus == StockStatus.outOfStock;

    return GestureDetector(
      onTap: onTap ?? () => Get.toNamed(AppRoutes.productDetail, arguments: product.id),
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          boxShadow: AppSpacing.shadowLevel1,
          border: Border.all(color: AppColors.border, width: 0.8),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            // Left Image (96x96)
            Stack(
              children: [
                SizedBox(
                  width: 100,
                  height: double.infinity,
                  child: CachedNetworkImage(
                    imageUrl: product.thumbnailUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: AppColors.surface),
                    errorWidget: (_, __, ___) => Container(color: AppColors.surface),
                  ),
                ),
                if (product.hasDiscount && !isOutOfStock)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '-${product.computedDiscountPercent}%',
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
              ],
            ),

            // Right Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            style: AppTextStyles.bodyMedium.copyWith(fontSize: 13),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Obx(() {
                          final isWish = wishlistController.isWishlisted(product.id);
                          return GestureDetector(
                            onTap: () {
                              if (!authService.isLoggedIn.value) {
                                authService.promptGuestLogin();
                              } else {
                                wishlistController.toggleWishlist(product);
                              }
                            },
                            child: Icon(
                              isWish ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              size: 18,
                              color: isWish ? AppColors.error : AppColors.textMuted,
                            ),
                          );
                        }),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (product.hasDiscount)
                              Text(
                                CurrencyFormatter.format(product.price),
                                style: AppTextStyles.strikethrough.copyWith(fontSize: 10),
                              ),
                            Text(
                              CurrencyFormatter.format(product.effectivePrice),
                              style: AppTextStyles.price.copyWith(fontSize: 14),
                            ),
                          ],
                        ),
                        if (!isOutOfStock)
                          ElevatedButton.icon(
                            onPressed: () => cartController.addItem(product),
                            icon: const Icon(Icons.add_shopping_cart_rounded, size: 14),
                            label: const Text('Beli', style: TextStyle(fontSize: 12)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                              minimumSize: const Size(64, 30),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                          )
                        else
                          Text('Habis', style: AppTextStyles.captionBold.copyWith(color: AppColors.error)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactCard(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Get.toNamed(AppRoutes.productDetail, arguments: product.id),
      child: Container(
        width: 145,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          boxShadow: AppSpacing.shadowLevel1,
          border: Border.all(color: AppColors.border, width: 0.8),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 110,
              width: double.infinity,
              child: CachedNetworkImage(
                imageUrl: product.thumbnailUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: AppColors.surface),
                errorWidget: (_, __, ___) => Container(color: AppColors.surface),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.format(product.effectivePrice),
                    style: AppTextStyles.price.copyWith(fontSize: 13),
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
