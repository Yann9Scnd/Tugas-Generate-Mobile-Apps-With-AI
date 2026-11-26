import 'package:flutter/material.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';

class QuantitySelector extends StatelessWidget {
  final int quantity;
  final int maxStock;
  final int minQuantity;
  final ValueChanged<int> onChanged;
  final double height;

  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.maxStock,
    this.minQuantity = 1,
    required this.onChanged,
    this.height = 36.0,
  });

  @override
  Widget build(BuildContext context) {
    final canDecrease = quantity > minQuantity;
    final canIncrease = quantity < maxStock;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildButton(
            icon: Icons.remove_rounded,
            isEnabled: canDecrease,
            onTap: () {
              if (canDecrease) {
                onChanged(quantity - 1);
              }
            },
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 36),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            alignment: Alignment.center,
            child: Text(
              '$quantity',
              style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          _buildButton(
            icon: Icons.add_rounded,
            isEnabled: canIncrease,
            onTap: () {
              if (canIncrease) {
                onChanged(quantity + 1);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required bool isEnabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: isEnabled ? onTap : null,
      borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
      child: SizedBox(
        width: height,
        height: height,
        child: Icon(
          icon,
          size: 16,
          color: isEnabled ? AppColors.textPrimary : AppColors.textMuted,
        ),
      ),
    );
  }
}
