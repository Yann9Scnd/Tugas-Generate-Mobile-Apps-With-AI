import 'package:flutter/material.dart';
import 'package:flutter_app/app/data/models/product_filter_model.dart';
import 'package:flutter_app/app/data/models/category_model.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/shared/widgets/app_button.dart';

class ProductFilterSheet extends StatefulWidget {
  final ProductFilterModel currentFilter;
  final List<CategoryModel> categories;
  final Function(ProductFilterModel) onApply;
  final VoidCallback onReset;

  const ProductFilterSheet({
    super.key,
    required this.currentFilter,
    required this.categories,
    required this.onApply,
    required this.onReset,
  });

  @override
  State<ProductFilterSheet> createState() => _ProductFilterSheetState();
}

class _ProductFilterSheetState extends State<ProductFilterSheet> {
  late String? _selectedCategory;
  late TextEditingController _minPriceController;
  late TextEditingController _maxPriceController;
  late bool _onlyDiscount;
  late bool _inStockOnly;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.currentFilter.categoryId;
    _minPriceController = TextEditingController(
      text: widget.currentFilter.minPrice != null ? widget.currentFilter.minPrice.toString() : '',
    );
    _maxPriceController = TextEditingController(
      text: widget.currentFilter.maxPrice != null ? widget.currentFilter.maxPrice.toString() : '',
    );
    _onlyDiscount = widget.currentFilter.onlyDiscount ?? false;
    _inStockOnly = widget.currentFilter.inStockOnly ?? false;
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.bottomSheetRadius)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Filter Produk', style: AppTextStyles.h2),
                  TextButton(
                    onPressed: () {
                      widget.onReset();
                      Navigator.pop(context);
                    },
                    child: const Text('Reset', style: TextStyle(color: AppColors.error)),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: AppSpacing.sm),

              // Kategori
              const Text('Kategori', style: AppTextStyles.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.categories.map((cat) {
                  final isSelected = _selectedCategory == cat.id;
                  return ChoiceChip(
                    label: Text(cat.name),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = selected ? cat.id : null;
                      });
                    },
                    selectedColor: AppColors.primaryLight,
                    backgroundColor: AppColors.surface,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      fontSize: 12,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Rentang Harga
              const Text('Rentang Harga (Rp)', style: AppTextStyles.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _minPriceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Harga Min',
                        prefixText: 'Rp ',
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('-'),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _maxPriceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Harga Max',
                        prefixText: 'Rp ',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Switch Diskon & Stok
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                title: const Text('Hanya Produk Diskon', style: AppTextStyles.body),
                value: _onlyDiscount,
                onChanged: (v) => setState(() => _onlyDiscount = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                title: const Text('Hanya Produk Tersedia (Ready Stock)', style: AppTextStyles.body),
                value: _inStockOnly,
                onChanged: (v) => setState(() => _inStockOnly = v),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Apply button
              AppButton(
                text: 'Terapkan Filter',
                onPressed: () {
                  final min = int.tryParse(_minPriceController.text.trim());
                  final max = int.tryParse(_maxPriceController.text.trim());
                  final newFilter = widget.currentFilter.copyWith(
                    categoryId: _selectedCategory,
                    minPrice: min,
                    maxPrice: max,
                    onlyDiscount: _onlyDiscount,
                    inStockOnly: _inStockOnly,
                  );
                  widget.onApply(newFilter);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
