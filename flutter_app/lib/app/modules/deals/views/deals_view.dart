import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/core/utils/currency_formatter.dart';
import '../controllers/deals_controller.dart';
import '../../product/widgets/product_card.dart';

class DealsView extends GetView<DealsController> {
  const DealsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Promo & Penawaran Spesial'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary)));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Promo Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  boxShadow: AppSpacing.shadowLevel1,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('SUPER FLASH SALE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
                    ),
                    const SizedBox(height: 8),
                    const Text('Hemat Hingga 50%!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
                    const SizedBox(height: 4),
                    Text('Penawaran terbatas untuk produk elektronik & gaya hidup.', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: controller.filterOptions.map((opt) {
                    final isSel = controller.selectedFilter.value == opt;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(opt),
                        selected: isSel,
                        onSelected: (val) {
                          if (val) controller.setFilter(opt);
                        },
                        selectedColor: AppColors.primaryLight,
                        backgroundColor: AppColors.surface,
                        labelStyle: TextStyle(
                          color: isSel ? AppColors.primary : AppColors.textPrimary,
                          fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Available Vouchers Section
              const Text('Kupon & Voucher Belanja', style: AppTextStyles.h2),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.availableCoupons.length,
                  separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, idx) {
                    final c = controller.availableCoupons[idx];
                    return Container(
                      width: 220,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                        border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                        boxShadow: AppSpacing.shadowLevel1,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.confirmation_num_outlined, color: AppColors.primary, size: 18),
                              const SizedBox(width: 6),
                              Text(c.code, style: AppTextStyles.captionBold.copyWith(color: AppColors.primaryDark, fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            c.type.name == 'percent' ? 'Diskon ${c.value}%' : 'Potongan Rp ${CurrencyFormatter.formatWithoutSymbol(c.value)}',
                            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            c.minPurchase != null ? 'Min. belanja ${CurrencyFormatter.format(c.minPurchase!)}' : 'Tanpa min. belanja',
                            style: AppTextStyles.caption.copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Discounted Products Grid
              const Text('Produk Promo Pilihan', style: AppTextStyles.h2),
              const SizedBox(height: AppSpacing.sm),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.dealProducts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.62,
                  crossAxisSpacing: AppSpacing.gridSpacing,
                  mainAxisSpacing: AppSpacing.gridSpacing,
                ),
                itemBuilder: (context, index) {
                  return ProductCard(
                    product: controller.dealProducts[index],
                    layout: ProductCardLayout.grid,
                  );
                },
              ),
            ],
          ),
        );
      }),
    );
  }
}
