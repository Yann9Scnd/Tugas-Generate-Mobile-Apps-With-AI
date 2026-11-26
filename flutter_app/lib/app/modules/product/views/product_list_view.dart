import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/core/network/api_result.dart';
import 'package:flutter_app/app/shared/widgets/empty_state.dart';
import 'package:flutter_app/app/data/models/product_filter_model.dart';
import 'package:flutter_app/app/shared/widgets/skeleton.dart';
import 'package:flutter_app/app/shared/widgets/app_text_field.dart';
import '../controllers/product_list_controller.dart';
import '../widgets/product_grid.dart';
import '../widgets/product_filter_sheet.dart';
import '../widgets/product_sort_sheet.dart';
import '../widgets/active_filter_chips.dart';

class ProductListView extends GetView<ProductListController> {
  const ProductListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Obx(() => Text(controller.pageTitle.value)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: 6),
            child: SearchField(
              controller: controller.searchController,
              hintText: 'Cari dalam daftar ini...',
              onChanged: controller.onSearchChanged,
              onClear: controller.onClearSearch,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter & Sort Sticky Control Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: 8),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: AppColors.divider)),
            ),
            child: Row(
              children: [
                // Filter Button
                OutlinedButton.icon(
                  onPressed: () {
                    Get.bottomSheet(
                      ProductFilterSheet(
                        currentFilter: controller.filter.value,
                        categories: controller.categories,
                        onApply: controller.applyFilter,
                        onReset: controller.resetFilter,
                      ),
                      isScrollControlled: true,
                    );
                  },
                  icon: const Icon(Icons.filter_list_rounded, size: 16),
                  label: Obx(() {
                    final hasFilter = controller.filter.value.hasActiveFilter;
                    return Text(
                      hasFilter ? 'Filter (Aktif)' : 'Filter',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: hasFilter ? FontWeight.w700 : FontWeight.w500,
                        color: hasFilter ? AppColors.primary : AppColors.textPrimary,
                      ),
                    );
                  }),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 8),

                // Sort Button
                OutlinedButton.icon(
                  onPressed: () {
                    Get.bottomSheet(
                      ProductSortSheet(
                        currentSort: controller.filter.value.sortBy,
                        onSelected: controller.applySort,
                      ),
                    );
                  },
                  icon: const Icon(Icons.swap_vert_rounded, size: 16),
                  label: Obx(() => Text(
                        controller.filter.value.sortBy.label,
                        style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                      )),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const Spacer(),

                // Grid / List Toggle
                Obx(
                  () => IconButton(
                    icon: Icon(
                      controller.isGridView.value ? Icons.view_list_rounded : Icons.grid_view_rounded,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: controller.toggleViewMode,
                    tooltip: 'Ganti Tampilan',
                  ),
                ),
              ],
            ),
          ),

          // Active filter chips bar
          Obx(
            () => ActiveFilterChips(
              filter: controller.filter.value,
              categoryName: controller.currentCategoryName,
              onClearCategory: () => controller.applyFilter(controller.filter.value.copyWith(categoryId: null)),
              onClearPrice: () => controller.applyFilter(controller.filter.value.copyWith(minPrice: null, maxPrice: null)),
              onClearDiscount: () => controller.applyFilter(controller.filter.value.copyWith(onlyDiscount: null)),
              onClearStock: () => controller.applyFilter(controller.filter.value.copyWith(inStockOnly: null)),
              onResetAll: controller.resetFilter,
            ),
          ),

          // Main Listing Content
          Expanded(
            child: Obx(() {
              switch (controller.viewState.value) {
                case ViewState.loading:
                  return _buildSkeletonList();
                case ViewState.error:
                  return ErrorState(
                    message: controller.errorMessage.value,
                    onRetry: controller.loadInitialData,
                  );
                case ViewState.empty:
                  return EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Produk Tidak Ditemukan',
                    message: 'Coba ubah kata kunci pencarian atau sesuaikan filter Anda.',
                    buttonText: 'Reset Filter',
                    onButtonPressed: controller.resetFilter,
                  );
                case ViewState.success:
                default:
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: controller.loadInitialData,
                    child: SingleChildScrollView(
                      controller: controller.scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                      child: ProductGrid(
                        products: controller.products,
                        isGridView: controller.isGridView.value,
                        isLoadingMore: controller.isLoadingMore.value,
                      ),
                    ),
                  );
              }
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonList() {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: AppSpacing.gridSpacing,
        mainAxisSpacing: AppSpacing.gridSpacing,
      ),
      itemBuilder: (_, __) => const ProductCardSkeleton(),
    );
  }
}
