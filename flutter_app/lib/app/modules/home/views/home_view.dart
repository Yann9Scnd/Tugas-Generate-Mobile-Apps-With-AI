import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import 'package:flutter_app/app/shared/widgets/section_header.dart';
import '../controllers/home_controller.dart';
import '../../product/controllers/product_list_controller.dart';
import '../../product/widgets/product_card.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: AppSpacing.pageHorizontal,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.shopping_bag_rounded, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 8),
            const Text(
              'Orenji',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.navy),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border_rounded, color: AppColors.textPrimary),
            onPressed: () => Get.toNamed(AppRoutes.wishlist),
            tooltip: 'Wishlist',
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary),
            onPressed: () => Get.toNamed(AppRoutes.notifications),
            tooltip: 'Notifikasi',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: 6),
            child: GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.search),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search_rounded, color: AppColors.primary, size: 20),
                    SizedBox(width: 10),
                    Text(
                      'Cari jutaan produk berkualitas di Orenji...',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary)));
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.loadHomeData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.md),

                // 1. Promotional Carousel Banner
                if (controller.banners.isNotEmpty) ...[
                  SizedBox(
                    height: 160,
                    child: PageView.builder(
                      controller: controller.bannerPageController,
                      onPageChanged: (i) => controller.bannerIndex.value = i,
                      itemCount: controller.banners.length,
                      itemBuilder: (context, idx) {
                        final b = controller.banners[idx];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CachedNetworkImage(
                                  imageUrl: b['image_url'],
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => Container(color: AppColors.surface),
                                  errorWidget: (_, __, ___) => Container(color: AppColors.primary),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Colors.black.withOpacity(0.65), Colors.transparent],
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 16,
                                  bottom: 16,
                                  right: 16,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        b['title'],
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        b['subtitle'],
                                        style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      controller.banners.length,
                      (i) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: controller.bannerIndex.value == i ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: controller.bannerIndex.value == i ? AppColors.primary : AppColors.border,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                // 2. Categories Circular Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                  child: const SectionHeader(
                    title: 'Kategori Pilihan',
                    actionText: 'Semua',
                    onActionTap: null,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 90,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                    itemCount: controller.categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                    itemBuilder: (context, idx) {
                      final cat = controller.categories[idx];
                      return GestureDetector(
                        onTap: () {
                          Get.toNamed(
                            AppRoutes.products,
                            arguments: ProductListArgs(title: cat.name, categoryId: cat.id),
                          );
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: cat.iconUrl != null
                                  ? CachedNetworkImage(
                                      imageUrl: cat.iconUrl!,
                                      fit: BoxFit.cover,
                                    )
                                  : const Icon(Icons.category_rounded, color: AppColors.primary, size: 24),
                            ),
                            const SizedBox(height: 6),
                            Text(cat.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // 3. Flash Sale Section with Countdown
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text('Flash Sale', style: AppTextStyles.h2),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Obx(
                              () => Text(
                                controller.countdownString,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => Get.toNamed(
                          AppRoutes.products,
                          arguments: ProductListArgs(title: 'Flash Sale', onlyDiscount: true),
                        ),
                        child: const Text('Lihat Semua', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 180,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                    itemCount: controller.flashSaleProducts.length,
                    separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.gridSpacing),
                    itemBuilder: (context, idx) {
                      return ProductCard(
                        product: controller.flashSaleProducts[idx],
                        layout: ProductCardLayout.compact,
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // 4. Recommended Products (Grid)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                  child: SectionHeader(
                    title: 'Rekomendasi Spesial',
                    onActionTap: () => Get.toNamed(
                      AppRoutes.products,
                      arguments: ProductListArgs(title: 'Rekomendasi Spesial'),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.recommendedProducts.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.62,
                      crossAxisSpacing: AppSpacing.gridSpacing,
                      mainAxisSpacing: AppSpacing.gridSpacing,
                    ),
                    itemBuilder: (context, idx) {
                      return ProductCard(
                        product: controller.recommendedProducts[idx],
                        layout: ProductCardLayout.grid,
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // 5. Best Selling
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                  child: SectionHeader(
                    title: 'Produk Terlaris',
                    onActionTap: () => Get.toNamed(
                      AppRoutes.products,
                      arguments: ProductListArgs(title: 'Produk Terlaris'),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 180,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                    itemCount: controller.bestSellingProducts.length,
                    separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.gridSpacing),
                    itemBuilder: (context, idx) {
                      return ProductCard(
                        product: controller.bestSellingProducts[idx],
                        layout: ProductCardLayout.compact,
                      );
                    },
                  ),
                ),

                // 6. Recently Viewed (if any)
                if (controller.recentlyViewedProducts.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                    child: const SectionHeader(
                      title: 'Terakhir Dilihat',
                      onActionTap: null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    height: 180,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                      itemCount: controller.recentlyViewedProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.gridSpacing),
                      itemBuilder: (context, idx) {
                        return ProductCard(
                          product: controller.recentlyViewedProducts[idx],
                          layout: ProductCardLayout.compact,
                        );
                      },
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        );
      }),
    );
  }
}
