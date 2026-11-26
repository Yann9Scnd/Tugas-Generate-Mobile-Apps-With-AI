import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import '../controllers/order_controller.dart';

class TrackingView extends GetView<OrderController> {
  const TrackingView({super.key});

  @override
  Widget build(BuildContext context) {
    final String orderId = Get.arguments is String ? Get.arguments : 'o_01';
    controller.loadTracking(orderId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Lacak Pesanan'),
      ),
      body: Obx(() {
        if (controller.isTrackingLoading.value) {
          return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary)));
        }

        final t = controller.trackingDetail.value;
        if (t == null) {
          return const Center(child: Text('Data pelacakan belum tersedia.'));
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => controller.loadTracking(orderId),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Delivery Status Card
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppSpacing.shadowLevel1,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Kurir: ${t.courier}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(4)),
                            child: Text(t.status, style: const TextStyle(color: AppColors.primaryDark, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('No. Resi: ${t.trackingNumber ?? '-'}', style: AppTextStyles.captionBold),
                      const SizedBox(height: 4),
                      Text('Estimasi Tiba: ${t.estimatedArrival ?? '-'}', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Vertical Timeline
                const Text('Riwayat Pengiriman', style: AppTextStyles.h2),
                const SizedBox(height: AppSpacing.md),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: t.events.length,
                  itemBuilder: (context, idx) {
                    final event = t.events[idx];
                    final isLatest = idx == 0;
                    final isLast = idx == t.events.length - 1;

                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Timeline indicator line & node
                          Column(
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: isLatest ? AppColors.primary : AppColors.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isLatest ? AppColors.primary : AppColors.textMuted,
                                    width: 3,
                                  ),
                                ),
                              ),
                              if (!isLast)
                                Expanded(
                                  child: Container(
                                    width: 2,
                                    color: AppColors.border,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: AppSpacing.md),

                          // Event content
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    event.status,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: isLatest ? FontWeight.bold : FontWeight.w500,
                                      color: isLatest ? AppColors.primary : AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(event.description, style: AppTextStyles.caption),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${event.occurredAt.day}/${event.occurredAt.month} ${event.occurredAt.hour.toString().padLeft(2, '0')}:${event.occurredAt.minute.toString().padLeft(2, '0')}',
                                    style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
