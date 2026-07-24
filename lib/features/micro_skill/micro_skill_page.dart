import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/theme/app_theme.dart';
import 'micro_skill_service.dart';
import 'micro_skill_detail_page.dart';
import 'micro_skill_recommendation_page.dart';

class MicroSkillPage extends StatefulWidget {
  const MicroSkillPage({super.key});

  @override
  State<MicroSkillPage> createState() => _MicroSkillPageState();
}

class _MicroSkillPageState extends State<MicroSkillPage> {
  final MicroSkillService _microSkillService = MicroSkillService();
  bool _isLoading = true;
  List<dynamic> _skills = [];
  List<dynamic> _recommendations = [];
  List<dynamic> _allRecommendations = [];

  @override
  void initState() {
    super.initState();
    _fetchSkills();
  }

  Future<void> _fetchSkills() async {
    setState(() => _isLoading = true);
    try {
      final data = await _microSkillService.getSubmissions();
      final prefs = await SharedPreferences.getInstance();
      final hidden = prefs.getStringList('hidden_micro_skills') ?? [];

      if (mounted) {
        setState(() {
          _skills = data['data'] != null ? (data['data']['submissions'] ?? []) : [];
          _allRecommendations = data['data'] != null ? (data['data']['recommendations'] ?? []) : [];
          _recommendations = _allRecommendations.where((r) => !hidden.contains(r['judul_micro'])).toList();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat tugas: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _hideRecommendation(String title) async {
    final prefs = await SharedPreferences.getInstance();
    final hidden = prefs.getStringList('hidden_micro_skills') ?? [];
    if (!hidden.contains(title)) {
      hidden.add(title);
      await prefs.setStringList('hidden_micro_skills', hidden);
    }
    setState(() {
      _recommendations.removeWhere((r) => r['judul_micro'] == title);
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas ditandai selesai')),
      );
    }
  }

  Future<void> _deleteSkill(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tugas'),
        content: const Text('Apakah Anda yakin ingin menghapus tugas ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      await _microSkillService.deleteSkill(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tugas berhasil dihapus'), backgroundColor: AppColors.secondary),
        );
        _fetchSkills();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus tugas: $e'), backgroundColor: AppColors.error),
        );
        setState(() => _isLoading = false);
      }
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
          : RefreshIndicator(
              onRefresh: _fetchSkills,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_recommendations.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Rekomendasi Tugas',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MicroSkillRecommendationPage(
                                    recommendations: _allRecommendations,
                                  ),
                                ),
                              ).then((_) => _fetchSkills());
                            },
                            child: const Text('Lihat Semua'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _recommendations.map((rec) => Padding(
                              padding: const EdgeInsets.only(right: 12.0),
                              child: _buildRecommendationCard(rec),
                            )).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    Text(
                      'Tugas Saya',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    if (_skills.isEmpty)
                      _buildEmptyState()
                    else
                      ..._skills.map((skill) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildSkillCard(skill),
                          )),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final availableTitles = _allRecommendations
              .map<String>((r) => r['judul_micro']?.toString() ?? '')
              .where((s) => s.isNotEmpty)
              .toList();
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MicroSkillDetailPage(availableTitles: availableTitles),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.psychology, size: 80, color: AppColors.outlineVariant),
          const SizedBox(height: 16),
          Text(
            'Belum ada tugas Mikro Skill',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.outline),
          ),
          const SizedBox(height: 8),
          Text(
            'Materi/Tugas yang sudah dikerjakan akan tampil di sini',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.outlineVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(Map<String, dynamic> item) {
    final title = item['judul_micro'] ?? 'Tugas Mikro Skill';
    final desc = item['deskripsi'] ?? 'Rekomendasi untuk dikerjakan';

    return Container(
      width: 260,
      margin: const EdgeInsets.only(bottom: 4), // Small bottom margin for shadow
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              InkWell(
                onTap: () => _hideRecommendation(title),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.outline.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 20, color: AppColors.outline),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, color: AppColors.outline),
          ),
          const SizedBox(height: 12),
          const Spacer(),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: () async {
                final link = item['link_micro'];
                if (link != null && link.toString().isNotEmpty) {
                  final uri = Uri.parse(link.toString());
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tidak dapat membuka link tersebut')),
                      );
                    }
                  }
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Link tidak tersedia')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('Buka Web'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                minimumSize: Size.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillCard(Map<String, dynamic> item) {
    final title = item['title'] ?? 'Tugas Mikro Skill';
    final status = item['status'] ?? 'pending';
    final id = item['id'] as int;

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

    return Container(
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
            crossAxisAlignment: CrossAxisAlignment.start,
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
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.more_vert, size: 20, color: AppColors.outline),
                onSelected: (value) async {
                  if (value == 'edit') {
                    final availableTitles = _allRecommendations
                        .map<String>((r) => r['judul_micro']?.toString() ?? '')
                        .where((s) => s.isNotEmpty)
                        .toList();
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MicroSkillDetailPage(
                          existingSubmission: item,
                          availableTitles: availableTitles,
                        ),
                      ),
                    );
                    if (result == true) _fetchSkills();
                  } else if (value == 'delete') {
                    _deleteSkill(id);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 18),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 18, color: AppColors.error),
                        SizedBox(width: 8),
                        Text('Hapus', style: TextStyle(color: AppColors.error)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (status != 'approved')
            Container(
              margin: const EdgeInsets.only(top: 4, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
          if (item['description'] != null) ...[
            Text(
              item['description'],
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, color: AppColors.outline),
            ),
          ],
        ],
      ),
    );
  }
}
