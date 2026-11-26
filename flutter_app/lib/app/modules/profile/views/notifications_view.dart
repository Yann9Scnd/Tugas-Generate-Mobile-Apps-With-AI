import 'package:flutter/material.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      {
        'title': 'Pesanan Sedang Dikirim! 🚚',
        'desc': 'Paket dengan nomor resi JT99281203912 sedang dalam perjalanan ke alamat Anda.',
        'time': '2 jam lalu',
        'isRead': false,
      },
      {
        'title': 'Flash Sale Elektronik Dimulai! ⚡',
        'desc': 'Dapatkan diskon hingga 50% untuk berbagai produk pilihan hari ini saja.',
        'time': '1 hari lalu',
        'isRead': true,
      },
      {
        'title': 'Kupon Diskon Khusus Untukmu! 🎟️',
        'desc': 'Gunakan kode HEMAT10 dan nikmati diskon 10% untuk belanjaan berikutnya.',
        'time': '3 hari lalu',
        'isRead': true,
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifikasi'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, idx) {
          final n = notifications[idx];
          return Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: n['isRead'] == true ? Colors.white : AppColors.primaryLight.withOpacity(0.5),
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(n['title'] as String, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                    Text(n['time'] as String, style: AppTextStyles.caption),
                  ],
                ),
                const SizedBox(height: 4),
                Text(n['desc'] as String, style: AppTextStyles.body),
              ],
            ),
          );
        },
      ),
    );
  }
}
