import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/core/utils/currency_formatter.dart';
import 'package:flutter_app/app/shared/widgets/app_button.dart';
import '../controllers/checkout_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkout Pembayaran'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (controller.currentStep.value > 0) {
              controller.prevStep();
            } else {
              Get.back();
            }
          },
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary)));
        }

        return Column(
          children: [
            // 3-Step Stepper Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: 12),
              color: Colors.white,
              child: Row(
                children: [
                  _buildStepItem(0, 'Pengiriman'),
                  _buildStepLine(0),
                  _buildStepItem(1, 'Pembayaran'),
                  _buildStepLine(1),
                  _buildStepItem(2, 'Konfirmasi'),
                ],
              ),
            ),
            const Divider(),

            // Step Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                child: Obx(() {
                  switch (controller.currentStep.value) {
                    case 0:
                      return _buildShippingStep();
                    case 1:
                      return _buildPaymentStep();
                    case 2:
                    default:
                      return _buildReviewStep();
                  }
                }),
              ),
            ),

            // Sticky Bottom Total & Action Button
            Container(
              padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: AppSpacing.shadowLevel2,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Total Pembayaran', style: AppTextStyles.caption),
                        Obx(
                          () => Text(
                            CurrencyFormatter.format(controller.total),
                            style: AppTextStyles.priceLarge.copyWith(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Obx(
                        () => AppButton(
                          text: controller.currentStep.value == 2 ? 'Buat Pesanan' : 'Lanjutkan',
                          isLoading: controller.isSubmitting.value,
                          onPressed: controller.currentStep.value == 2
                              ? controller.createOrder
                              : controller.nextStep,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStepItem(int stepIndex, String title) {
    final isActive = controller.currentStep.value == stepIndex;
    final isDone = controller.currentStep.value > stepIndex;

    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isDone
                ? AppColors.success
                : isActive
                    ? AppColors.primary
                    : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive || isDone ? Colors.transparent : AppColors.border,
            ),
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : Text(
                    '${stepIndex + 1}',
                    style: TextStyle(
                      color: isActive ? Colors.white : AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(int stepIndex) {
    final isDone = controller.currentStep.value > stepIndex;
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        color: isDone ? AppColors.success : AppColors.border,
      ),
    );
  }

  // STEP 1: SHIPPING
  Widget _buildShippingStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Alamat Pengiriman', style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.sm),
        ...controller.addresses.map((addr) {
          final isSelected = controller.selectedAddress.value?.id == addr.id;
          return GestureDetector(
            onTap: () => controller.selectedAddress.value = addr,
            child: Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 1.5 : 1,
                ),
                boxShadow: isSelected ? AppSpacing.shadowLevel1 : null,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Radio<String>(
                    value: addr.id,
                    groupValue: controller.selectedAddress.value?.id,
                    activeColor: AppColors.primary,
                    onChanged: (val) => controller.selectedAddress.value = addr,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(addr.label, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                            if (addr.isDefault) ...[
                              const SizedBox(width: 6),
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
                        const SizedBox(height: 2),
                        Text('${addr.recipientName} (${addr.phone})', style: AppTextStyles.body),
                        const SizedBox(height: 2),
                        Text(addr.fullAddress, style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: AppSpacing.xl),
        const Text('Pilih Jasa Kurir & Ekspedisi', style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.sm),
        ...controller.shippingOptions.map((ship) {
          final isSelected = controller.selectedShipping.value?.code == ship.code;
          return GestureDetector(
            onTap: () => controller.selectedShipping.value = ship,
            child: Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Radio<String>(
                    value: ship.code,
                    groupValue: controller.selectedShipping.value?.code,
                    activeColor: AppColors.primary,
                    onChanged: (_) => controller.selectedShipping.value = ship,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ship.name, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                        Text('Estimasi tiba ${ship.etaDays}', style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                  Text(
                    CurrencyFormatter.format(ship.cost),
                    style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // STEP 2: PAYMENT & VOUCHER
  Widget _buildPaymentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Voucher Input Section
        const Text('Kode Promo / Kupon', style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.voucherController,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: HEMAT10, ORENJI20',
                        prefixIcon: Icon(Icons.confirmation_num_outlined, color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: controller.applyVoucher,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(80, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Pakai'),
                  ),
                ],
              ),
              if (controller.couponError.value.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    controller.couponError.value,
                    style: const TextStyle(color: AppColors.error, fontSize: 12),
                  ),
                ),
              if (controller.appliedCoupon.value != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Kupon Aktif: ${controller.appliedCoupon.value!.code}',
                        style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      GestureDetector(
                        onTap: controller.removeVoucher,
                        child: const Icon(Icons.close_rounded, size: 16, color: AppColors.success),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.xl),
        const Text('Metode Pembayaran (Mock Simulation)', style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.sm),
        ...controller.paymentMethods.map((method) {
          final isSelected = controller.selectedPaymentMethod.value == method;
          return GestureDetector(
            onTap: () => controller.selectedPaymentMethod.value = method,
            child: Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Radio<String>(
                    value: method,
                    groupValue: controller.selectedPaymentMethod.value,
                    activeColor: AppColors.primary,
                    onChanged: (val) => controller.selectedPaymentMethod.value = val!,
                  ),
                  const SizedBox(width: 4),
                  Text(method, style: AppTextStyles.bodyMedium.copyWith(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // STEP 3: REVIEW & SUMMARY
  Widget _buildReviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ringkasan Pesanan', style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.sm),

        // Product items preview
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
            itemCount: controller.checkoutItems.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, idx) {
              final item = controller.checkoutItems[idx];
              return Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.product.name, style: AppTextStyles.bodyMedium),
                        Text(
                          '${item.quantity}x @ ${CurrencyFormatter.format(item.unitPrice)}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    CurrencyFormatter.format(item.unitPrice * item.quantity),
                    style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              );
            },
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        // Delivery & Payment Snapshot
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kirim ke: ${controller.selectedAddress.value?.recipientName ?? '-'}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
              Text(controller.selectedAddress.value?.fullAddress ?? '-', style: AppTextStyles.caption),
              const Divider(),
              Text('Metode Pengiriman: ${controller.selectedShipping.value?.name ?? '-'}', style: AppTextStyles.bodyMedium),
              Text('Metode Pembayaran: ${controller.selectedPaymentMethod.value}', style: AppTextStyles.bodyMedium),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        // Price Breakdown
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _buildPriceRow('Subtotal Belanja', CurrencyFormatter.format(controller.subtotal)),
              if (controller.voucherDiscount > 0)
                _buildPriceRow('Diskon Kupon', '- ${CurrencyFormatter.format(controller.voucherDiscount)}', color: AppColors.success),
              _buildPriceRow(
                'Ongkos Kirim',
                controller.shippingCost == 0 ? 'GRATIS' : CurrencyFormatter.format(controller.shippingCost),
                color: controller.shippingCost == 0 ? AppColors.success : null,
              ),
              const Divider(),
              _buildPriceRow('Total Belanja', CurrencyFormatter.format(controller.total), isBold: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value, {Color? color, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 15 : 13)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              fontSize: isBold ? 16 : 13,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
