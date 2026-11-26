import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/core/utils/currency_formatter.dart';
import 'package:flutter_app/app/data/models/order_model.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import 'package:flutter_app/app/shared/widgets/app_button.dart';

class OrderConfirmationView extends StatelessWidget {
  const OrderConfirmationView({super.key});

  @override
  Widget build(BuildContext context) {
    final OrderModel? order = Get.arguments is OrderModel ? Get.arguments as OrderModel : null;

    return PopScope(
      canPop: false,
      onPopInvoked: (_) => Get.offAllNamed(AppRoutes.mainShell),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: const BoxDecoration(
                    color: AppColors.successLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                    size: 72,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const Text('Pesanan Berhasil Dibuat!', style: AppTextStyles.h1),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Terima kasih telah berbelanja di Orenji. Pesanan Anda sedang diproses oleh penjual.',
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),

                if (order != null) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('No. Pesanan', style: AppTextStyles.caption),
                            Text(order.orderNumber, style: AppTextStyles.captionBold.copyWith(color: AppColors.primaryDark)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Pembayaran', style: AppTextStyles.caption),
                            Text(CurrencyFormatter.format(order.total), style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],

                const Spacer(),
                AppButton(
                  text: 'Lacak Pesanan',
                  onPressed: () {
                    if (order != null) {
                      Get.offNamed(AppRoutes.tracking, arguments: order.id);
                    } else {
                      Get.offNamed(AppRoutes.orders);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () => Get.offAllNamed(AppRoutes.mainShell),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.buttonRadius)),
                  ),
                  child: const Text('Lanjut Belanja', style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
