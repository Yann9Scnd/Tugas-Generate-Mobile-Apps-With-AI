import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/shared/widgets/app_button.dart';
import 'package:flutter_app/app/shared/widgets/empty_state.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import '../controllers/profile_controller.dart';

class AddressesView extends GetView<ProfileController> {
  const AddressesView({super.key});

  @override
  Widget build(BuildContext context) {
    controller.loadAddresses();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Daftar Alamat'),
      ),
      body: Obx(() {
        if (controller.isLoadingAddresses.value) {
          return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary)));
        }

        if (controller.addresses.isEmpty) {
          return EmptyState(
            icon: Icons.location_off_outlined,
            title: 'Belum Ada Alamat',
            message: 'Tambahkan alamat pengiriman Anda untuk mempermudah proses belanja.',
            buttonText: 'Tambah Alamat Baru',
            onButtonPressed: () => Get.toNamed(AppRoutes.addEditAddress),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          itemCount: controller.addresses.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, idx) {
            final addr = controller.addresses[idx];
            return Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(color: addr.isDefault ? AppColors.primary : AppColors.border),
                boxShadow: AppSpacing.shadowLevel1,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(addr.label, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                          if (addr.isDefault) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('Utama', style: TextStyle(color: AppColors.primaryDark, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20),
                        onPressed: () => controller.deleteAddress(addr.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${addr.recipientName} (${addr.phone})', style: AppTextStyles.body),
                  const SizedBox(height: 2),
                  Text(addr.fullAddress, style: AppTextStyles.caption),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Get.toNamed(AppRoutes.addEditAddress, arguments: addr),
                      child: const Text('Ubah Alamat', style: TextStyle(color: AppColors.primary)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
        color: Colors.white,
        child: SafeArea(
          child: AppButton(
            text: 'Tambah Alamat Baru',
            icon: Icons.add_rounded,
            onPressed: () => Get.toNamed(AppRoutes.addEditAddress),
          ),
        ),
      ),
    );
  }
}
