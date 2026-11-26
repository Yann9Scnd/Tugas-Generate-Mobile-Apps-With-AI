import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import 'package:flutter_app/app/shared/widgets/empty_state.dart';
import '../controllers/wishlist_controller.dart';
import '../../product/widgets/product_card.dart';

class WishlistView extends GetView<WishlistController> {
  const WishlistView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Wishlist Saya'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary)));
        }

        if (controller.wishlistProducts.isEmpty) {
          return EmptyState(
            icon: Icons.favorite_border_rounded,
            title: 'Wishlist Masih Kosong',
            message: 'Simpan produk impian Anda di sini agar mudah dibeli nanti.',
            buttonText: 'Jelajahi Produk',
            onButtonPressed: () => Get.offNamed(AppRoutes.mainShell),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          itemCount: controller.wishlistProducts.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, idx) {
            return ProductCard(
              product: controller.wishlistProducts[idx],
              layout: ProductCardLayout.list,
            );
          },
        );
      }),
    );
  }
}
