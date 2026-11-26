import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/core/services/storage_service.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Get.find<StorageService>();
    final isGrid = storage.isGridView.obs;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Obx(
                    () => SwitchListTile(
                      activeColor: AppColors.primary,
                      title: const Text('Default Tampilan Grid', style: AppTextStyles.bodyMedium),
                      subtitle: const Text('Tampilkan produk dalam mode 2 kolom', style: AppTextStyles.caption),
                      value: isGrid.value,
                      onChanged: (val) {
                        isGrid.value = val;
                        storage.setGridView(val);
                      },
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('Bahasa', style: AppTextStyles.bodyMedium),
                    subtitle: const Text('Bahasa Indonesia', style: AppTextStyles.caption),
                    trailing: const Icon(Icons.language_rounded, color: AppColors.textMuted),
                  ),
                  const Divider(),
                  const ListTile(
                    title: Text('Versi Aplikasi', style: AppTextStyles.bodyMedium),
                    subtitle: Text('1.0.0 (Build 20261125)', style: AppTextStyles.caption),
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
