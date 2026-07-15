import 'package:flutter/material.dart';
import '../shared/theme/app_theme.dart';
import 'attendance/attendance_page.dart';
import 'attendance/history_page.dart';
import 'profile/profile_page.dart';
import 'logbook/logbook_page.dart';
import 'micro_skill/micro_skill_page.dart';
import 'sharing_session/sharing_session_page.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  List<Widget> get _screens => [
    DashboardScreen(onNavigate: (index) => setState(() => _selectedIndex = index)),
    HistoryScreen(onNavigate: (index) => setState(() => _selectedIndex = index)),
    const LogbookPage(),
    const MicroSkillPage(),
    const SharingSessionPage(),
    const EditProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keep screens alive in stack
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: Container(
        height: 80 + MediaQuery.of(context).padding.bottom,
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          boxShadow: [
            BoxShadow(
              color: Color(0x0D000000), // rgba(0,0,0,0.05)
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: 6,
            itemBuilder: (context, index) {
              final isSelected = _selectedIndex == index;
              final itemWidth = MediaQuery.of(context).size.width / 3;
              
              final destinations = [
                {'label': 'Dashboard', 'icon': Icons.dashboard_outlined, 'selectedIcon': Icons.dashboard},
                {'label': 'History', 'icon': Icons.history_outlined, 'selectedIcon': Icons.history},
                {'label': 'Logbook', 'icon': Icons.menu_book_outlined, 'selectedIcon': Icons.menu_book},
                {'label': 'Micro Skill', 'icon': Icons.psychology_outlined, 'selectedIcon': Icons.psychology},
                {'label': 'Sharing', 'icon': Icons.co_present_outlined, 'selectedIcon': Icons.co_present},
                {'label': 'Profile', 'icon': Icons.person_outline, 'selectedIcon': Icons.person},
              ];
              
              final dest = destinations[index];
              
              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                child: SizedBox(
                  width: itemWidth,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          isSelected ? dest['selectedIcon'] as IconData : dest['icon'] as IconData,
                          color: isSelected ? AppColors.primary : AppColors.outline,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dest['label'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? AppColors.primary : AppColors.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const PlaceholderScreen({super.key, required this.title, required this.icon});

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
                color: AppColors.primary.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 64, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(title, style: textTheme.headlineMedium),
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
