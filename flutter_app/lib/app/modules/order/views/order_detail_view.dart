import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/core/utils/currency_formatter.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import 'package:flutter_app/app/shared/widgets/app_button.dart';
import '../controllers/order_controller.dart';

class OrderDetailView extends GetView<OrderController> {
  const OrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final String orderId = Get.arguments is String ? Get.arguments : 'o_01';
    controller.loadOrderDetail(orderId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary)));
        }

        final order = controller.currentOrderDetail.value;
        if (order == null) {
          return const Center(child: Text('Pesanan tidak ditemukan.'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Card
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Status: ${order.status.label}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                        Text('No. ${order.orderNumber}', style: AppTextStyles.caption),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () => Get.toNamed(AppRoutes.tracking, arguments: order.id),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(80, 36),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Lacak'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Items
              const Text('Daftar Produk', style: AppTextStyles.h3),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: order.items.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, idx) {
                    final item = order.items[idx];
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.nameSnapshot, style: AppTextStyles.bodyMedium),
                              Text('${item.quantity}x @ ${CurrencyFormatter.format(item.unitPrice)}', style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                        Text(CurrencyFormatter.format(item.total), style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Address Snapshot
              const Text('Alamat Penerima', style: AppTextStyles.h3),
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.addressSnapshot['recipient_name'] ?? '-', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                    Text(order.addressSnapshot['phone'] ?? '-', style: AppTextStyles.body),
                    Text(
                      '${order.addressSnapshot['street'] ?? ''}, ${order.addressSnapshot['district'] ?? ''}, ${order.addressSnapshot['city'] ?? ''}, ${order.addressSnapshot['province'] ?? ''} ${order.addressSnapshot['postal_code'] ?? ''}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Payment Summary
              const Text('Rincian Pembayaran', style: AppTextStyles.h3),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _buildRow('Subtotal', CurrencyFormatter.format(order.subtotal)),
                    if (order.discountTotal > 0)
                      _buildRow('Diskon', '- ${CurrencyFormatter.format(order.discountTotal)}', color: AppColors.success),
                    _buildRow('Ongkos Kirim', order.shippingCost == 0 ? 'GRATIS' : CurrencyFormatter.format(order.shippingCost)),
                    const Divider(),
                    _buildRow('Total Akhir', CurrencyFormatter.format(order.total), isBold: true),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Cancel button if eligible
              if (order.canBeCancelled) ...[
                AppButton(
                  text: 'Batalkan Pesanan',
                  variant: AppButtonVariant.destructive,
                  onPressed: () {
                    Get.defaultDialog(
                      title: 'Batalkan Pesanan',
                      middleText: 'Apakah Anda yakin ingin membatalkan pesanan ini?',
                      textConfirm: 'Ya, Batalkan',
                      textCancel: 'Kembali',
                      confirmTextColor: Colors.white,
                      buttonColor: AppColors.error,
                      onConfirm: () {
                        Get.back();
                        controller.cancelOrder(order.id, 'Dibatalkan oleh pembeli');
                      },
                    );
                  },
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildRow(String label, String value, {Color? color, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w600, color: color ?? AppColors.textPrimary)),
        ],
      ),
    );
  }
}
