import 'package:flutter/material.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';

class HelpView extends StatelessWidget {
  const HelpView({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      {
        'q': 'Bagaimana cara melakukan pemesanan?',
        'a': 'Pilih produk yang Anda inginkan, masukkan ke keranjang belanja, klik Checkout, lengkapi alamat dan metode pembayaran, lalu tekan Buat Pesanan.',
      },
      {
        'q': 'Berapa lama estimasi pengiriman paket?',
        'a': 'Pengiriman reguler rata-rata memakan waktu 2 hingga 3 hari kerja, sedangkan opsi ekspres tiba dalam 1 hari kerja.',
      },
      {
        'q': 'Bagaimana cara melacak pesanan saya?',
        'a': 'Buka menu Pesanan Saya di tab Akun, pilih pesanan yang ingin Anda pantau, lalu tekan tombol Lacak Pesanan.',
      },
      {
        'q': 'Apakah pembayaran di aplikasi ini aman?',
        'a': 'Tentu saja. Tahap ini menggunakan simulasi pembayaran mock yang aman tanpa risiko biaya nyata.',
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Bantuan & FAQ'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
        itemCount: faqs.length,
        itemBuilder: (context, idx) {
          final faq = faqs[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ExpansionTile(
              title: Text(faq['q']!, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
              childrenPadding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text(faq['a']!, style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          );
        },
      ),
    );
  }
}
