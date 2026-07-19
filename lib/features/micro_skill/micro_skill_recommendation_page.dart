import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/theme/app_theme.dart';

class MicroSkillRecommendationPage extends StatefulWidget {
  final List<dynamic> recommendations;

  const MicroSkillRecommendationPage({
    super.key,
    required this.recommendations,
  });

  @override
  State<MicroSkillRecommendationPage> createState() => _MicroSkillRecommendationPageState();
}

class _MicroSkillRecommendationPageState extends State<MicroSkillRecommendationPage> {
  List<String> _hiddenRecs = [];

  @override
  void initState() {
    super.initState();
    _loadHiddenRecs();
  }

  Future<void> _loadHiddenRecs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _hiddenRecs = prefs.getStringList('hidden_micro_skills') ?? [];
    });
  }

  Future<void> _toggleRecommendation(String title) async {
    final prefs = await SharedPreferences.getInstance();
    final hidden = prefs.getStringList('hidden_micro_skills') ?? [];
    bool isMarked = false;

    if (hidden.contains(title)) {
      hidden.remove(title);
    } else {
      hidden.add(title);
      isMarked = true;
    }
    
    await prefs.setStringList('hidden_micro_skills', hidden);
    
    setState(() {
      _hiddenRecs = hidden;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isMarked ? 'Tugas ditandai selesai' : 'Tanda selesai dibatalkan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Semua Rekomendasi'),
        backgroundColor: AppColors.surfaceContainerLowest,
      ),
      body: widget.recommendations.isEmpty
          ? Center(
              child: Text(
                'Belum ada rekomendasi tugas',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.outline),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.recommendations.length,
              itemBuilder: (context, index) {
                final rec = widget.recommendations[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: _buildRecommendationCard(context, rec),
                );
              },
            ),
    );
  }

  Widget _buildRecommendationCard(BuildContext context, Map<String, dynamic> item) {
    final title = item['judul_micro'] ?? 'Tugas Mikro Skill';
    final desc = item['deskripsi'] ?? 'Rekomendasi untuk dikerjakan';

    return Container(
      width: double.infinity,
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
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              InkWell(
                onTap: () => _toggleRecommendation(title),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _hiddenRecs.contains(title) ? Colors.green : AppColors.outline.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check, size: 20, color: _hiddenRecs.contains(title) ? Colors.white : AppColors.outline),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            style: const TextStyle(fontSize: 14, color: AppColors.outline),
          ),
          const SizedBox(height: 16),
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
}
