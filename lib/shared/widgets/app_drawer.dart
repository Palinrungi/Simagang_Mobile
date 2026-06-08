import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppDrawer extends StatelessWidget {
  final Function(int) onNavigate;

  const AppDrawer({super.key, required this.onNavigate});

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Icon(
          icon,
          color: AppColors.primary.withOpacity(0.9),
          size: 26,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w600,
            fontSize: 16,
            letterSpacing: 0.3,
          ),
        ),
        hoverColor: AppColors.primary.withOpacity(0.05),
        splashColor: AppColors.primary.withOpacity(0.1),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Drawer(
      backgroundColor: AppColors.surfaceContainerLowest,
      elevation: 0,
      child: Column(
        children: [
          DrawerHeader(
            margin: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              border: Border(
                bottom: BorderSide(
                  color: AppColors.outlineVariant.withOpacity(0.3),
                  width: 1,
                ),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 80,
                    errorBuilder: (context, error, stackTrace) => Text(
                      'SIMAGANG',
                      style: textTheme.headlineMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Text(
                  //   'Sistem Manajemen Magang',
                  //   style: textTheme.titleSmall?.copyWith(
                  //     color: AppColors.outline,
                  //     fontWeight: FontWeight.w500,
                  //     letterSpacing: 0.5,
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildDrawerItem(
            icon: Icons.dashboard_outlined,
            title: 'Dashboard',
            onTap: () {
              Navigator.pop(context);
              onNavigate(0);
            },
          ),
          _buildDrawerItem(
            icon: Icons.history_outlined,
            title: 'History',
            onTap: () {
              Navigator.pop(context);
              onNavigate(1);
            },
          ),
          _buildDrawerItem(
            icon: Icons.menu_book_outlined,
            title: 'Logbook',
            onTap: () {
              Navigator.pop(context);
              onNavigate(2);
            },
          ),
          _buildDrawerItem(
            icon: Icons.psychology_outlined,
            title: 'Micro Skill',
            onTap: () {
              Navigator.pop(context);
              onNavigate(3);
            },
          ),
          _buildDrawerItem(
            icon: Icons.person_outline,
            title: 'Profile',
            onTap: () {
              Navigator.pop(context);
              onNavigate(4);
            },
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Versi 1.0.0',
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.outlineVariant,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
