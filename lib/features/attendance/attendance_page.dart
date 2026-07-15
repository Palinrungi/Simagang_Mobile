import 'package:intl/intl.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/app_drawer.dart';
import '../micro_skill/micro_skill_page.dart';
import 'attendance_service.dart';
import 'history_page.dart';
import '../auth/auth_provider.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int)? onNavigate;

  const DashboardScreen({super.key, this.onNavigate});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AttendanceService _attendanceService = AttendanceService();
  bool _isLoading = false;
  Map<String, dynamic>? _todayData;

  @override
  void initState() {
    super.initState();
    _loadTodayAttendance();
  }

  Future<void> _loadTodayAttendance() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data = await _attendanceService.getTodayAttendance();
      if (mounted) setState(() => _todayData = data);
    } catch (e) {
      // API might not be ready, handle silently for UI
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleCheckInOut(bool isCheckIn, {String? status}) async {
    setState(() => _isLoading = true);
    try {
      if (isCheckIn) {
        await _attendanceService.checkIn(status: status ?? 'hadir');
      } else {
        await _attendanceService.checkOut();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isCheckIn ? 'Check-in berhasil' : 'Check-out berhasil',
            ),
            backgroundColor: AppColors.secondary,
          ),
        );
      }
      await _loadTodayAttendance();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showCheckInStatusModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
      builder: (context) {
        final textTheme = Theme.of(context).textTheme;
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pilih Status Kehadiran', style: textTheme.titleLarge),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(
                  Icons.check_circle,
                  color: AppColors.secondary,
                ),
                title: const Text('Hadir'),
                onTap: () {
                  Navigator.pop(context);
                  _handleCheckInOut(true, status: 'hadir');
                },
              ),
              ListTile(
                leading: const Icon(Icons.info, color: AppColors.primary),
                title: const Text('Izin'),
                onTap: () {
                  Navigator.pop(context);
                  _handleCheckInOut(true, status: 'izin');
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.local_hospital,
                  color: AppColors.tertiary,
                ),
                title: const Text('Sakit'),
                onTap: () {
                  Navigator.pop(context);
                  _handleCheckInOut(true, status: 'sakit');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    // Margins from Stitch Design System
    const double containerMargin = 20.0;
    const double stackMd = 16.0;
    const double stackLg = 24.0;

    return Scaffold(
      drawer: AppDrawer(onNavigate: widget.onNavigate ?? (index) {}),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu, color: AppColors.primary),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        title: Image.asset(
          'assets/images/logo.png',
          height: 40,
          errorBuilder: (context, error, stackTrace) {
            return Text(
              'SIMAGANG',
              style: textTheme.titleLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            );
          },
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
                    'https://ui-avatars.com/api/?name=Peserta&background=random',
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
                              context.watch<AuthProvider>().user?['name'] ?? 'Peserta',
                              style: textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'KOMDIGI Intern • ${context.watch<AuthProvider>().user?['role'] ?? 'Peserta'}',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.watch<AuthProvider>().user?['intern_data']?['institusi']?['nama_institusi'] ?? 'Belum ada institusi',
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
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Status Absensi Hari Ini',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _todayData != null && _todayData!['server_time'] != null ? DateFormat('EEEE, dd MMM yyyy', 'id').format(DateTime.parse(_todayData!['server_time'])) : DateFormat('EEEE, dd MMM yyyy', 'id').format(DateTime.now()),
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              _todayData?['data'] != null ? (_todayData!['data']['status'] as String).toUpperCase() : 'BELUM ABSEN',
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
                              child: Column(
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
                                    _todayData?['data']?['check_in'] != null
                                        ? _todayData!['data']['check_in']
                                                  .toString()
                                                  .substring(11, 16) +
                                              ' WITA'
                                        : '--:-- WITA',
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
                              child: Column(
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
                                    _todayData?['data']?['check_out'] != null
                                        ? _todayData!['data']['check_out']
                                                  .toString()
                                                  .substring(11, 16) +
                                              ' WITA'
                                        : '--:-- WITA',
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
                                  'https://picsum.photos/200',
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
                              onPressed: _isLoading
                                  ? () {}
                                  : () {
                                      bool hasCheckedIn =
                                          _todayData?['data']?['check_in'] != null;
                                      bool hasCheckedOut =
                                          _todayData?['data']?['check_out'] != null;

                                      if (!hasCheckedIn) {
                                        _showCheckInStatusModal();
                                      } else if (!hasCheckedOut) {
                                        _handleCheckInOut(false);
                                      }
                                    },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (_isLoading)
                                    const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  else ...[
                                    Icon(
                                      _todayData?['data']?['check_in'] == null
                                          ? Icons.login
                                          : Icons.logout,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _todayData?['data']?['check_in'] == null
                                          ? 'Check In Sekarang'
                                          : (_todayData?['data']?['check_out'] ==
                                                    null
                                                ? 'Check Out'
                                                : 'Sudah Selesai'),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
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
                      value: context.watch<AuthProvider>().user?['summary']?['hadir']?.toString() ?? '-',
                      label: 'Hari Hadir',
                    ),
                    _buildBentoItem(
                      textTheme: textTheme,
                      borderColor: AppColors.tertiary,
                      iconColor: AppColors.tertiary,
                      icon: Icons.medical_services,
                      value: context.watch<AuthProvider>().user?['summary']?['sakit']?.toString() ?? '-',
                      label: 'Sakit',
                    ),
                    _buildBentoItem(
                      textTheme: textTheme,
                      borderColor: AppColors.primary,
                      iconColor: AppColors.primary,
                      icon: Icons.assignment,
                      value: context.watch<AuthProvider>().user?['summary']?['logbook']?.toString() ?? '-',
                      label: 'Laporan',
                    ),
                    _buildBentoItem(
                      textTheme: textTheme,
                      borderColor: const Color(0xFF005236),
                      iconColor: const Color(0xFF005236),
                      icon: Icons.psychology,
                      value: context.watch<AuthProvider>().user?['summary']?['micro_skill']?.toString() ?? '-',
                      label: 'Mikro Skill',
                      hasProBadge: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MicroSkillPage(),
                          ),
                        );
                      },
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
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HistoryScreen(),
                          ),
                        );
                      },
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
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Container(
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
