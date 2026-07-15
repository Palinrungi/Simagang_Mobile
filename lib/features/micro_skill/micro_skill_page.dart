import 'package:flutter/material.dart';
import '../../shared/theme/app_theme.dart';
import 'micro_skill_service.dart';
import 'micro_skill_detail_page.dart';

class MicroSkillPage extends StatefulWidget {
  const MicroSkillPage({super.key});

  @override
  State<MicroSkillPage> createState() => _MicroSkillPageState();
}

class _MicroSkillPageState extends State<MicroSkillPage> {
  final MicroSkillService _microSkillService = MicroSkillService();
  bool _isLoading = true;
  List<dynamic> _skills = [];

  @override
  void initState() {
    super.initState();
    _fetchSkills();
  }

  Future<void> _fetchSkills() async {
    setState(() => _isLoading = true);
    try {
      final data = await _microSkillService.getSubmissions();
      if (mounted) {
        setState(() {
          _skills = data['data'] != null ? (data['data']['submissions'] ?? []) : [];
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat tugas: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mikro Skill'),
        backgroundColor: AppColors.surfaceContainerLowest,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchSkills),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _skills.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: _fetchSkills,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _skills.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = _skills[index];
                  return _buildSkillCard(item);
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const MicroSkillDetailPage(),
            ),
          );
          if (result == true) {
            _fetchSkills();
          }
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.upload_file),
        label: const Text('Upload Tugas'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.psychology, size: 80, color: AppColors.outlineVariant),
          const SizedBox(height: 16),
          Text(
            'Belum ada tugas Mikro Skill',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: AppColors.outline),
          ),
          const SizedBox(height: 8),
          Text(
            'Materi/Tugas yang sudah dikerjakan akan tampil di sini',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.outlineVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillCard(Map<String, dynamic> item) {
    final title = item['title'] ?? 'Tugas Mikro Skill';
    final status = item['status'] ?? 'pending';

    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (status) {
      case 'approved':
        statusColor = AppColors.secondary;
        statusText = 'Selesai & Dinilai';
        statusIcon = Icons.check_circle;
        break;
      case 'rejected':
        statusColor = AppColors.error;
        statusText = 'Perlu Perbaikan';
        statusIcon = Icons.error;
        break;
      default:
        statusColor = AppColors.outline;
        statusText = 'Menunggu Penilaian';
        statusIcon = Icons.hourglass_empty;
    }

    return InkWell(
      onTap: () {
        // Navigasi ke detail jika ingin melihat ulasan
      },
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.surfaceContainerHigh),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 12, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (item['description'] != null) ...[
              const SizedBox(height: 8),
              Text(
                item['description'],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, color: AppColors.outline),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
