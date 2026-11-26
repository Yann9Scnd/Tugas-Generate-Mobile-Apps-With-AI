import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/core/utils/currency_formatter.dart';
import 'package:flutter_app/app/data/models/order_model.dart';
import 'package:flutter_app/app/shared/widgets/empty_state.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import '../controllers/order_controller.dart';

class OrdersView extends GetView<OrderController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
      ),
      body: Column(
        children: [
          // Tabs Horizontal Filter
          Container(
            height: 48,
            color: Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
              itemCount: controller.statusTabs.length,
              itemBuilder: (context, idx) {
                return Obx(() {
                  final isSelected = controller.selectedTab.value == idx;
                  return GestureDetector(
                    onTap: () => controller.onTabChanged(idx),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isSelected ? AppColors.primary : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: Text(
                        controller.statusTabs[idx],
                        style: TextStyle(
                          color: isSelected ? AppColors.primary : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                });
              },
            ),
          ),
          const Divider(),

          // Orders List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary)));
              }

              if (controller.orders.isEmpty) {
                return EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Belum Ada Pesanan',
                  message: 'Anda belum memiliki transaksi pesanan pada status ini.',
                  buttonText: 'Mulai Belanja',
                  onButtonPressed: () => Get.offNamed(AppRoutes.mainShell),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                itemCount: controller.orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, idx) {
                  final order = controller.orders[idx];
                  return _buildOrderCard(order);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    Color statusBg;
    Color statusText;

    switch (order.status) {
      case OrderStatus.pendingPayment:
        statusBg = AppColors.warningLight;
        statusText = AppColors.warning;
        break;
      case OrderStatus.processing:
        statusBg = AppColors.primaryLight;
        statusText = AppColors.primaryDark;
        break;
      case OrderStatus.shipped:
      case OrderStatus.delivered:
        statusBg = AppColors.successLight;
        statusText = AppColors.success;
        break;
      case OrderStatus.cancelled:
        statusBg = AppColors.errorLight;
        statusText = AppColors.error;
        break;
    }

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.orderDetail, arguments: order.id),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: AppColors.border),
          boxShadow: AppSpacing.shadowLevel1,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header (Order Number + Status)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(order.orderNumber, style: AppTextStyles.captionBold),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(4)),
                  child: Text(order.status.label, style: TextStyle(color: statusText, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const Divider(height: 16),

            // First item preview
            if (order.items.isNotEmpty) ...[
              Row(
                children: [
                  if (order.items.first.thumbnailUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CachedNetworkImage(
                        imageUrl: order.items.first.thumbnailUrl!,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.items.first.nameSnapshot, style: AppTextStyles.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text('${order.items.first.quantity} barang', style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                ],
              ),
              if (order.items.length > 1) ...[
                const SizedBox(height: 4),
                Text('+ ${order.items.length - 1} produk lainnya', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
              ],
            ],
            const Divider(height: 16),

            // Footer (Total + Action)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Pembayaran', style: AppTextStyles.caption),
                    Text(CurrencyFormatter.format(order.total), style: AppTextStyles.price.copyWith(fontSize: 14)),
                  ],
                ),
                ElevatedButton(
                  onPressed: () => Get.toNamed(AppRoutes.tracking, arguments: order.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(100, 32),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('Lacak', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
