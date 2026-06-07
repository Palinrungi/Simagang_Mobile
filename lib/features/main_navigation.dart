import 'package:flutter/material.dart';
import '../shared/theme/app_theme.dart';
import 'attendance/attendance_page.dart';
import 'attendance/history_page.dart';
import 'profile/profile_page.dart';
import 'logbook/logbook_page.dart';
import 'micro_skill/micro_skill_page.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  List<Widget> get _screens => [
    const DashboardScreen(),
    const HistoryScreen(),
    const LogbookPage(),
    const MicroSkillPage(),
    const EditProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keep screens alive in stack
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Color(0x0D000000), // rgba(0,0,0,0.05)
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          backgroundColor: AppColors.surfaceContainerLowest,
          indicatorColor: AppColors.primary.withOpacity(0.1),
          destinations: [
            NavigationDestination(
              icon: Icon(
                Icons.dashboard_outlined,
                color: _selectedIndex == 0 ? AppColors.primary : AppColors.outline,
              ),
              selectedIcon: const Icon(Icons.dashboard, color: AppColors.primary),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.history_outlined,
                color: _selectedIndex == 1 ? AppColors.primary : AppColors.outline,
              ),
              selectedIcon: const Icon(Icons.history, color: AppColors.primary),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.menu_book_outlined,
                color: _selectedIndex == 2 ? AppColors.primary : AppColors.outline,
              ),
              selectedIcon: const Icon(Icons.menu_book, color: AppColors.primary),
              label: 'Logbook',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.psychology_outlined,
                color: _selectedIndex == 3 ? AppColors.primary : AppColors.outline,
              ),
              selectedIcon: const Icon(Icons.psychology, color: AppColors.primary),
              label: 'Tugas',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.person_outline,
                color: _selectedIndex == 4 ? AppColors.primary : AppColors.outline,
              ),
              selectedIcon: const Icon(Icons.person, color: AppColors.primary),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 64, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Halaman ini sedang dalam pengembangan.',
              style: textTheme.bodyMedium?.copyWith(color: AppColors.outline),
            ),
          ],
        ),
      ),
    );
  }
}
