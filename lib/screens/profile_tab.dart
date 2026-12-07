import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../models/user_model.dart';
import 'auth_screen.dart';

class ProfileTab extends StatelessWidget {
  final UserModel userModel;
  const ProfileTab({super.key, required this.userModel});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: userModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              'Dashboard Pengguna',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            children: [
              // User Profile Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border, width: 1.0),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        userModel.name.isNotEmpty ? userModel.name[0].toUpperCase() : 'U',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userModel.name,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            userModel.email,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              userModel.role,
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AuthScreen(userModel: userModel),
                          ),
                        );
                      },
                      icon: const Icon(PhosphorIcons.user, color: AppColors.textSecondary, size: 20),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Statistics Grid
              Row(
                children: [
                  _buildStatCard(
                    '${userModel.scanCount}',
                    'Bahan Dipindai',
                    PhosphorIcons.camera,
                    AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    '${userModel.favoriteRecipes.length}',
                    'Resep Disimpan',
                    PhosphorIcons.heartFill,
                    AppColors.accent,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStatCard(
                    '${userModel.cookedCount}',
                    'Resep Dimasak',
                    PhosphorIcons.check,
                    AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    'Level 4',
                    'Koki Nusantara',
                    PhosphorIcons.sparkle,
                    AppColors.accent,
                  ),
                ],
              ),

              const SizedBox(height: 24),
              Text(
                'Pengaturan Akun',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              _buildMenuItem(
                PhosphorIcons.compass,
                'Preferensi Masakan & Alergi',
                'Atur bahan yang disukai atau dihindari',
                () {},
              ),
              _buildMenuItem(
                PhosphorIcons.heart,
                'Riwayat Pemindaian',
                'Daftar bahan yang pernah Anda pindai',
                () {},
              ),

              const SizedBox(height: 20),

              if (userModel.isLoggedIn)
                OutlinedButton(
                  onPressed: () {
                    userModel.logout();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Anda keluar dari akun')),
                    );
                  },
                  child: const Text('Keluar dari Akun'),
                )
              else
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AuthScreen(userModel: userModel),
                      ),
                    );
                  },
                  child: const Text('Masuk / Buat Akun'),
                ),

              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String value, String title, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 10),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(icon, color: AppColors.primary, size: 20),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: const Icon(PhosphorIcons.arrowRight, size: 12, color: AppColors.textSecondary),
      ),
    );
  }
}
