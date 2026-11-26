import 'package:flutter/material.dart';
import 'package:flutter_app/app/data/models/product_model.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/modules/product/widgets/product_card.dart';

class ProductGrid extends StatelessWidget {
  final List<ProductModel> products;
  final bool isGridView;
  final ScrollController? scrollController;
  final bool isLoadingMore;

  const ProductGrid({
    super.key,
    required this.products,
    this.isGridView = true,
    this.scrollController,
    this.isLoadingMore = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isGridView) {
      return Column(
        children: [
          GridView.builder(
            controller: scrollController,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.62,
              crossAxisSpacing: AppSpacing.gridSpacing,
              mainAxisSpacing: AppSpacing.gridSpacing,
            ),
            itemBuilder: (context, index) {
              return ProductCard(
                product: products[index],
                layout: ProductCardLayout.grid,
              );
            },
          ),
          if (isLoadingMore)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation(AppColors.primary)),
                ),
              ),
            ),
        ],
      );
    } else {
      return ListView.separated(
        controller: scrollController,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: products.length + (isLoadingMore ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (index == products.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation(AppColors.primary)),
                ),
              ),
            );
          }
          return ProductCard(
            product: products[index],
            layout: ProductCardLayout.list,
          );
        },
      );
    }
  }
}
