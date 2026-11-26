import 'package:flutter/material.dart';
import 'package:flutter_app/app/data/models/product_filter_model.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/core/utils/currency_formatter.dart';

class ActiveFilterChips extends StatelessWidget {
  final ProductFilterModel filter;
  final String? categoryName;
  final VoidCallback onClearCategory;
  final VoidCallback onClearPrice;
  final VoidCallback onClearDiscount;
  final VoidCallback onClearStock;
  final VoidCallback onResetAll;

  const ActiveFilterChips({
    super.key,
    required this.filter,
    this.categoryName,
    required this.onClearCategory,
    required this.onClearPrice,
    required this.onClearDiscount,
    required this.onClearStock,
    required this.onResetAll,
  });

  @override
  Widget build(BuildContext context) {
    if (!filter.hasActiveFilter) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: 6),
      child: Row(
        children: [
          // Clear all button
          ActionChip(
            label: const Text('Reset', style: TextStyle(fontSize: 11, color: AppColors.error)),
            onPressed: onResetAll,
            backgroundColor: AppColors.errorLight,
          ),
          const SizedBox(width: 8),

          // Category Chip
          if (filter.categoryId != null && categoryName != null) ...[
            _buildChip('Kategori: $categoryName', onClearCategory),
            const SizedBox(width: 8),
          ],

          // Price Chip
          if (filter.minPrice != null || filter.maxPrice != null) ...[
            _buildChip(
              'Harga: ${filter.minPrice != null ? CurrencyFormatter.format(filter.minPrice!) : '0'} - ${filter.maxPrice != null ? CurrencyFormatter.format(filter.maxPrice!) : 'Max'}',
              onClearPrice,
            ),
            const SizedBox(width: 8),
          ],

          // Only Discount Chip
          if (filter.onlyDiscount == true) ...[
            _buildChip('Hanya Diskon', onClearDiscount),
            const SizedBox(width: 8),
          ],

          // In Stock Only Chip
          if (filter.inStockOnly == true) ...[
            _buildChip('Ready Stock', onClearStock),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildChip(String text, VoidCallback onDeleted) {
    return Chip(
      label: Text(text, style: const TextStyle(fontSize: 11, color: AppColors.primaryDark)),
      backgroundColor: AppColors.primaryLight,
      deleteIcon: const Icon(Icons.close_rounded, size: 14, color: AppColors.primaryDark),
      onDeleted: onDeleted,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
