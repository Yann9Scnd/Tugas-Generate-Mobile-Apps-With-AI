import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/routes/app_routes.dart';
import 'package:flutter_app/app/shared/widgets/app_button.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Akun Saya'),
      ),
      body: Obx(() {
        final isLoggedIn = controller.authService.isLoggedIn.value;
        final user = controller.authService.currentUser.value;

        if (!isLoggedIn) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_outline_rounded, size: 64, color: AppColors.primary),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('Selamat Datang di Orenji', style: AppTextStyles.h1),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Masuk atau daftar sekarang untuk melihat profil, pesanan, dan alamat tersimpan.',
                    style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    text: 'Masuk ke Akun',
                    onPressed: () => Get.toNamed(AppRoutes.login),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton(
                    onPressed: () => Get.toNamed(AppRoutes.register),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.buttonRadius)),
                    ),
                    child: const Text('Daftar Akun Baru', style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: Column(
            children: [
              // User Card Header
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppSpacing.shadowLevel1,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: AppColors.primaryLight,
                      backgroundImage: user?.avatarUrl != null ? CachedNetworkImageProvider(user!.avatarUrl!) : null,
                      child: user?.avatarUrl == null
                          ? Text(
                              user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'U',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                            )
                          : null,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.name ?? 'Pengguna Orenji', style: AppTextStyles.h2),
                          const SizedBox(height: 2),
                          Text(user?.email ?? '', style: AppTextStyles.caption),
                          if (user?.phone?.isNotEmpty == true)
                            Text(user!.phone!, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Menu Group 1: Transactions
              _buildMenuCard([
                _buildMenuItem(
                  icon: Icons.receipt_long_outlined,
                  title: 'Pesanan Saya',
                  subtitle: 'Riwayat transaksi & status pengiriman',
                  onTap: () => Get.toNamed(AppRoutes.orders),
                ),
                _buildMenuItem(
                  icon: Icons.location_on_outlined,
                  title: 'Daftar Alamat',
                  subtitle: 'Kelola alamat pengiriman barang',
                  onTap: () => Get.toNamed(AppRoutes.addresses),
                ),
                _buildMenuItem(
                  icon: Icons.favorite_border_rounded,
                  title: 'Wishlist Favorit',
                  subtitle: 'Produk yang Anda sukai',
                  onTap: () => Get.toNamed(AppRoutes.wishlist),
                ),
              ]),
              const SizedBox(height: AppSpacing.md),

              // Menu Group 2: App & Settings
              _buildMenuCard([
                _buildMenuItem(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifikasi',
                  subtitle: 'Informasi pesanan & promo',
                  onTap: () => Get.toNamed(AppRoutes.notifications),
                ),
                _buildMenuItem(
                  icon: Icons.settings_outlined,
                  title: 'Pengaturan',
                  subtitle: 'Tampilan & preferensi aplikasi',
                  onTap: () => Get.toNamed(AppRoutes.settings),
                ),
                _buildMenuItem(
                  icon: Icons.help_outline_rounded,
                  title: 'Bantuan & FAQ',
                  subtitle: 'Pertanyaan seputar layanan Orenji',
                  onTap: () => Get.toNamed(AppRoutes.help),
                ),
              ]),
              const SizedBox(height: AppSpacing.lg),

              // Logout Button
              AppButton(
                text: 'Keluar dari Akun',
                variant: AppButtonVariant.destructive,
                icon: Icons.logout_rounded,
                onPressed: controller.logout,
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildMenuCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: AppColors.primaryDark, size: 20),
      ),
      title: Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: AppTextStyles.caption),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textMuted),
      onTap: onTap,
    );
  }
}
