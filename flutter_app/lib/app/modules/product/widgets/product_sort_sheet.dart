import 'package:flutter/material.dart';
import 'package:flutter_app/app/data/models/product_filter_model.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';

class ProductSortSheet extends StatelessWidget {
  final ProductSort currentSort;
  final Function(ProductSort) onSelected;

  const ProductSortSheet({
    super.key,
    required this.currentSort,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.bottomSheetRadius)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text('Urutkan Berdasarkan', style: AppTextStyles.h2),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(),
            ...ProductSort.values.map((sort) {
              final isSelected = currentSort == sort;
              return ListTile(
                title: Text(
                  sort.label,
                  style: isSelected
                      ? AppTextStyles.bodyMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)
                      : AppTextStyles.body,
                ),
                trailing: isSelected
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
                    : null,
                onTap: () {
                  onSelected(sort);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
