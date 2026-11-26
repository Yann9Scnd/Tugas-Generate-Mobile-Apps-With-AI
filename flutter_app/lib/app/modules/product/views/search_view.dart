import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/modules/product/controllers/search_controller.dart' as search_ctrl;

class SearchView extends GetView<search_ctrl.SearchController> {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: controller.textController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onSubmitted: controller.submitSearch,
          style: AppTextStyles.body,
          decoration: const InputDecoration(
            hintText: 'Cari produk impian Anda...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            prefixIcon: Icon(Icons.search_rounded, color: AppColors.primary),
            fillColor: Colors.transparent,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward_rounded, color: AppColors.primary),
            onPressed: () => controller.submitSearch(controller.textController.text),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search History
            Obx(() {
              if (controller.searchHistory.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Riwayat Pencarian', style: AppTextStyles.h3),
                      TextButton(
                        onPressed: controller.clearHistory,
                        child: const Text('Hapus Semua', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: controller.searchHistory.map((query) {
                      return ActionChip(
                        avatar: const Icon(Icons.history_rounded, size: 16, color: AppColors.textSecondary),
                        label: Text(query, style: const TextStyle(fontSize: 12)),
                        backgroundColor: AppColors.surface,
                        onPressed: () => controller.submitSearch(query),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              );
            }),

            // Popular Searches
            const Text('Pencarian Populer', style: AppTextStyles.h3),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller.popularSearches.map((query) {
                return ActionChip(
                  avatar: const Icon(Icons.trending_up_rounded, size: 16, color: AppColors.primary),
                  label: Text(query, style: const TextStyle(fontSize: 12, color: AppColors.primaryDark)),
                  backgroundColor: AppColors.primaryLight,
                  onPressed: () => controller.submitSearch(query),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
