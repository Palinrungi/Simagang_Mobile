import 'package:flutter/material.dart';
import '../../models/sharing_session.dart';
import '../../shared/theme/app_theme.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class SharingSessionDetailPage extends StatelessWidget {
  final int sessionId;
  final SharingSession session;

  const SharingSessionDetailPage({
    super.key,
    required this.sessionId,
    required this.session,
  });

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMMM yyyy', 'id').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  Future<void> _launchUrl(String? urlString) async {
    if (urlString == null || urlString.isEmpty) return;
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Detail Sharing Session'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (session.documentationPhotoUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  session.documentationPhotoUrl!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: double.infinity,
                    height: 200,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                  ),
                ),
              ),
            if (session.documentationPhotoUrl != null) const SizedBox(height: 16),
            
            Text(
              session.title ?? 'Tanpa Judul',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildInfoRow(Icons.calendar_today, 'Tanggal', _formatDate(session.sessionDate)),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.access_time, 'Waktu', session.startTime ?? '-'),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.location_on, 'Lokasi', session.location ?? '-'),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.person, 'Pemateri', session.speakerName ?? '-'),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.person_outline, 'Moderator', session.moderatorName ?? '-'),
            
            const SizedBox(height: 24),
            const Text(
              'Deskripsi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              session.description ?? 'Tidak ada deskripsi',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.outline,
                height: 1.5,
              ),
            ),
            
            const SizedBox(height: 32),
            if (session.evaluationFormLink != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _launchUrl(session.evaluationFormLink),
                  icon: const Icon(Icons.link),
                  label: const Text('Isi Form Evaluasi'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.outline,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
