import 'package:flutter/material.dart';
import '../theme/theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    // Margins from Stitch Design System
    const double containerMargin = 20.0;
    const double stackMd = 16.0;
    const double stackLg = 24.0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: AppColors.primary),
          onPressed: () {},
        ),
        title: Text(
          'SIMAGANG',
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: containerMargin),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surfaceDim, width: 2),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuBv6K3GbJCRltC8JMbFGX6gOgBLiqI8g5f--ffW4HSz7VsB2kvYQoA0pg4CV8uV4KVTty9RBRFstYmVkPq99hnPwkmxCNS4AYBa61fbAVDYxHzY7yFdvMT6yZ9kXVIXRtf9bNryEyKyCL3r0DJIr9Q-a-vzDKCMciGGMQChufRNBemKWbrm-VbDJoEGGvWFld6gv-YO7RItGircIw5333E6MoL0O6D8Zx77s7RehQIEa9dh4u4TyQeJ4JGFDg_ikV24XwIThM1xNsM',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 600;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(
              left: containerMargin,
              right: containerMargin,
              top: stackMd,
              bottom: 100, // Account for Bottom Navigation Bar
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Hero Section
                Container(
                  padding: const EdgeInsets.all(stackLg),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0D000000), // rgba(0, 0, 0, 0.05)
                        blurRadius: 20,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selamat Datang,'.toUpperCase(),
                              style: textTheme.labelMedium?.copyWith(
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Bintang Palinrungi',
                              style: textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'KOMDIGI Intern • Batch 2026',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Universitas Negeri Makassar',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.outlineVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.school,
                          color: AppColors.primary,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: stackLg),

                // Attendance Status Card
                Container(
                  padding: const EdgeInsets.all(stackLg),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryContainer],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x262563EB), // rgba(37, 99, 235, 0.15)
                        blurRadius: 16,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Status Absensi Hari Ini',
                                style: textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Senin, 18 Mar 2024',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: const Text(
                              'HADIR',
                              style: TextStyle(
                                color: AppColors.onSecondaryContainer,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: stackLg),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.lg,
                                ),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.1),
                                ),
                              ),
                              child: const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Check In',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '08:00 WIB',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.lg,
                                ),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.1),
                                ),
                              ),
                              child: const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Check Out',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '--:-- WIB',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: stackLg),
                      Row(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 2,
                                style: BorderStyle.solid,
                              ),
                              image: const DecorationImage(
                                image: NetworkImage(
                                  'https://lh3.googleusercontent.com/aida-public/AB6AXuAbj3zNrrTFq_0qiDJ0e_MIun5l7O6Fqr5WxmT-QzsbhV1zBjw9NfKEFHcQ7W6nggJ1oNpDEyajBH566yiLynR6QJgH1dupSXvJmh596Sz87HpA8AL6YG4rr5uNNTRWqCsDX2arPEDeNm0wRq9EstTZXYvQBihFZL9DIMXaR_0CanIta0AnQlt14_V9yC4xHmr6RZwuD8DcrWDQ-3hjxZQ0Q4K1TpWzenBAVGmAUZP0hnw7WXF32HBqY7VC6L7NoA8hJgnAcnDw8cc',
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text(
                              'Foto check-in berhasil diunggah dari Kantor Pusat KOMDIGI.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: stackLg),
                      SizedBox(
                        width: double.infinity,
                        child:
                            ElevatedButton.styleFrom(
                              backgroundColor: AppColors.surfaceContainerLowest,
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.card,
                                ),
                              ),
                            ).buildElevatedButton(
                              onPressed: () {},
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.logout, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Check Out',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: stackLg),

                // Ringkasan Kegiatan
                Text('Ringkasan Kegiatan', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: isWide ? 4 : 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: [
                    _buildBentoItem(
                      textTheme: textTheme,
                      borderColor: AppColors.secondary,
                      iconColor: AppColors.secondary,
                      icon: Icons.event_available,
                      value: '22',
                      label: 'Hari Hadir',
                    ),
                    _buildBentoItem(
                      textTheme: textTheme,
                      borderColor: AppColors.tertiary,
                      iconColor: AppColors.tertiary,
                      icon: Icons.medical_services,
                      value: '1',
                      label: 'Sakit',
                    ),
                    _buildBentoItem(
                      textTheme: textTheme,
                      borderColor: AppColors.primary,
                      iconColor: AppColors.primary,
                      icon: Icons.assignment,
                      value: '18',
                      label: 'Laporan',
                    ),
                    _buildBentoItem(
                      textTheme: textTheme,
                      borderColor: const Color(0xFF005236),
                      iconColor: const Color(0xFF005236),
                      icon: Icons.psychology,
                      value: '5',
                      label: 'Mikro Skill',
                      hasProBadge: true,
                    ),
                  ],
                ),
                const SizedBox(height: stackLg),

                // Akses Cepat
                Text('Akses Cepat', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                Column(
                  children: [
                    _buildQuickLink(
                      icon: Icons.history,
                      title: 'Riwayat Absensi',
                      onTap: () {},
                    ),
                    const SizedBox(height: 8),
                    _buildQuickLink(
                      icon: Icons.edit_note,
                      title: 'Ajukan Izin/Sakit',
                      onTap: () {},
                    ),
                    const SizedBox(height: 8),
                    _buildQuickLink(
                      icon: Icons.help_center,
                      title: 'Pusat Bantuan',
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBentoItem({
    required TextTheme textTheme,
    required Color borderColor,
    required Color iconColor,
    required IconData icon,
    required String value,
    required String label,
    bool hasProBadge = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border(left: BorderSide(color: borderColor, width: 4)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    value,
                    style: textTheme.headlineMedium?.copyWith(height: 1.1),
                  ),
                  if (hasProBadge) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryContainer.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: const Text(
                        'PRO',
                        style: TextStyle(
                          color: AppColors.onSecondaryContainer,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(label, style: textTheme.labelMedium),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickLink({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 20,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.history,
                  color: AppColors.primary,
                  size: 20,
                ),
              ).replaceWidgetIfIconDiffers(icon),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.outlineVariant),
            ],
          ),
        ),
      ),
    );
  }
}

// Helper extension to dynamically replace widgets in helper methods
extension _WidgetHelper on Widget {
  Widget replaceWidgetIfIconDiffers(IconData newIcon) {
    if (this is Container) {
      final container = this as Container;
      if (container.child is Icon) {
        return Container(
          padding: container.padding,
          decoration: container.decoration,
          child: Icon(newIcon, color: AppColors.primary, size: 20),
        );
      }
    }
    return this;
  }
}

extension _ButtonHelper on ButtonStyle {
  Widget buildElevatedButton({
    required VoidCallback onPressed,
    required Widget child,
  }) {
    return ElevatedButton(onPressed: onPressed, style: this, child: child);
  }
}
