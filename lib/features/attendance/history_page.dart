import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/app_drawer.dart';
import '../auth/auth_provider.dart';
import 'attendance_service.dart';
import 'package:intl/intl.dart';
import '../../core/storage.dart';
import '../../core/constants.dart';

class HistoryScreen extends StatefulWidget {
  final Function(int)? onNavigate;

  const HistoryScreen({super.key, this.onNavigate});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _currentPage = 1;
  final AttendanceService _attendanceService = AttendanceService();
  bool _isLoading = true;

  String _formatToWita(dynamic dateString) {
    if (dateString == null) return '--:-- WITA';
    try {
      DateTime dt = DateTime.parse(dateString.toString());
      DateTime witaTime = dt.isUtc ? dt.add(const Duration(hours: 8)) : dt;
      return DateFormat('HH:mm').format(witaTime) + ' WITA';
    } catch (e) {
      if (dateString.toString().length >= 16) {
        return dateString.toString().substring(11, 16) + ' WITA';
      }
      return '--:-- WITA';
    }
  }

  List<dynamic> _records = [];
  Map<String, dynamic> _meta = {};
  String? _token;

  @override
  void initState() {
    super.initState();
    _fetchTokenAndHistory();
  }

  Future<void> _fetchTokenAndHistory() async {
    _token = await AppStorage.getToken();
    await _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final response = await _attendanceService.getHistory(page: _currentPage);
      if (mounted) {
        setState(() {
          _records = response['data'] ?? [];
          _meta = response['meta'] ?? {};
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat history: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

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
                image: DecorationImage(
                  image: NetworkImage(
                    context.watch<AuthProvider>().user?['intern_data']?['photo_path'] != null
                      ? '${ApiConstants.baseUrl}/storage/${context.watch<AuthProvider>().user!['intern_data']['photo_path']}'
                      : 'https://ui-avatars.com/api/?name=${context.watch<AuthProvider>().user?['name'] ?? 'Peserta'}&background=random',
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

          return RefreshIndicator(
            onRefresh: () async {
              _currentPage = 1;
              await _fetchTokenAndHistory();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.only(
              left: containerMargin,
              right: containerMargin,
              top: stackMd,
              bottom: 100, // Bottom navigation height compensation
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Title & Action Button
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Riwayat Absensi', style: textTheme.headlineLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Pantau kehadiran dan performa magang harian Anda di sini.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: stackLg),

                // Stats Summary Cards
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: isWide ? 4 : 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _buildStatCard(
                      label: 'Total Hadir',
                      value: '-',
                      unit: 'Hari',
                      borderColor: AppColors.primary,
                      unitColor: AppColors.primary,
                      unitBgColor: AppColors.primary.withOpacity(0.1),
                    ),
                    _buildStatCard(
                      label: 'Total Izin',
                      value: '-',
                      unit: 'Hari',
                      borderColor: AppColors.secondary,
                      unitColor: AppColors.secondary,
                      unitBgColor: AppColors.secondary.withOpacity(0.1),
                    ),
                    _buildStatCard(
                      label: 'Alfa',
                      value: '-',
                      unit: 'Hari',
                      borderColor: AppColors.tertiary,
                      unitColor: AppColors.tertiary,
                      unitBgColor: AppColors.tertiary.withOpacity(0.1),
                    ),
                    _buildStatCard(
                      label: 'Disiplin',
                      value: '-',
                      icon: Icons.trending_up,
                      borderColor: AppColors.outlineVariant,
                      iconColor: AppColors.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: stackLg),

                // "+ Absensi Baru" Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.card),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {},
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          'Absensi Baru',
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: stackLg),

                // Attendance List Container
                Container(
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(stackMd),
                        child: Text(
                          'Data Absensi',
                          style: textTheme.titleMedium,
                        ),
                      ),
                      const Divider(
                        height: 1,
                        color: AppColors.surfaceContainerLow,
                      ),

                      // Records ListView
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _records.length,
                        separatorBuilder: (context, index) => const Divider(
                          height: 1,
                          color: AppColors.surfaceContainerLow,
                        ),
                        itemBuilder: (context, index) {
                          final record = _records[index];
                          final dateStr = record['date'] ?? '';
                          final dateObj = DateTime.tryParse(dateStr);
                          final displayDate = dateObj != null
                              ? DateFormat(
                                  'EEEE, dd MMM yyyy',
                                  'id',
                                ).format(dateObj)
                              : dateStr;
                          final status = (record['status'] as String? ?? 'Alfa')
                              .toUpperCase();
                          final checkIn = _formatToWita(record['check_in']);
                          final checkOut = _formatToWita(record['check_out']);
                          final photoCheckIn = record['photo_path'];
                          final photoCheckOut = record['photo_checkout'];

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    // Date & Week Info
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            displayDate,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: AppColors.onSurface,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          const Text(
                                            'Riwayat Absen',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: AppColors.outline,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Status Badge
                                    Expanded(
                                      flex: 2,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 4,
                                          horizontal: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: status == 'HADIR'
                                              ? AppColors.primary.withOpacity(
                                                  0.1,
                                                )
                                              : AppColors.outlineVariant
                                                    .withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          status,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: status == 'HADIR'
                                                ? AppColors.primary
                                                : AppColors.outlineVariant,
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Time Info
                                    Expanded(
                                      flex: 2,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            checkIn,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            checkOut,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.outline,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (photoCheckIn != null ||
                                    photoCheckOut != null)
                                  const SizedBox(height: 12),
                                if (photoCheckIn != null ||
                                    photoCheckOut != null)
                                  Row(
                                    children: [
                                      if (photoCheckIn != null)
                                        _buildPhotoThumbnail(
                                          photoCheckIn,
                                          'In',
                                          _token,
                                        ),
                                      if (photoCheckIn != null &&
                                          photoCheckOut != null)
                                        const SizedBox(width: 8),
                                      if (photoCheckOut != null)
                                        _buildPhotoThumbnail(
                                          photoCheckOut,
                                          'Out',
                                          _token,
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                          );
                        },
                      ),

                      // Pagination Controls
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(AppRadius.card),
                            bottomRight: Radius.circular(AppRadius.card),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Menampilkan ${_records.length} dari 24 entri',
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                _buildPageArrow(Icons.chevron_left, () {
                                  if (_currentPage > 1) {
                                    setState(() => _currentPage--);
                                  }
                                }),
                                const SizedBox(width: 4),
                                _buildPageNumButton('1', _currentPage == 1),
                                const SizedBox(width: 4),
                                _buildPageNumButton('2', _currentPage == 2),
                                const SizedBox(width: 4),
                                _buildPageArrow(Icons.chevron_right, () {
                                  if (_currentPage < 2) {
                                    setState(() => _currentPage++);
                                  }
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    String? unit,
    IconData? icon,
    required Color borderColor,
    Color? unitColor,
    Color? unitBgColor,
    Color? iconColor,
  }) {
    final textTheme = Theme.of(context).textTheme;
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
          Text(
            label.toUpperCase(),
            style: textTheme.labelMedium?.copyWith(
              fontSize: 10,
              letterSpacing: 1.0,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: textTheme.headlineMedium?.copyWith(fontSize: 22),
              ),
              if (unit != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: unitBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    unit,
                    style: TextStyle(
                      color: unitColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              if (icon != null) Icon(icon, color: iconColor, size: 20),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg = AppColors.secondary.withOpacity(0.1);
    Color fg = AppColors.secondary;
    if (status.toUpperCase() == 'IZIN') {
      bg = AppColors.primary.withOpacity(0.1);
      fg = AppColors.primary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildPageArrow(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.outlineVariant),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: AppColors.onSurface),
        ),
      ),
    );
  }

  Widget _buildPhotoThumbnail(String path, String label, String? token) {
    if (token == null) return const SizedBox();
    final filename = path.split('/').last;
    final url = '${ApiConstants.baseUrl}/attendance/photo/$filename';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.outline),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.network(
            url,
            headers: {'Authorization': 'Bearer $token'},
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 50,
              height: 50,
              color: AppColors.surfaceContainerHigh,
              child: const Icon(
                Icons.broken_image,
                size: 20,
                color: AppColors.outline,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPageNumButton(String num, bool isActive) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : Colors.transparent,
        border: isActive ? null : Border.all(color: AppColors.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        num,
        style: TextStyle(
          color: isActive ? Colors.white : AppColors.onSurface,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
