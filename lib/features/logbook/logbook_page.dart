import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../shared/theme/app_theme.dart';
import '../../core/storage.dart';
import 'logbook_service.dart';
import 'logbook_form_page.dart';

class LogbookPage extends StatefulWidget {
  const LogbookPage({super.key});

  @override
  State<LogbookPage> createState() => _LogbookPageState();
}

class _LogbookPageState extends State<LogbookPage> {
  final LogbookService _logbookService = LogbookService();
  bool _isLoading = true;
  List<dynamic> _logbooks = [];
  String? _token;

  @override
  void initState() {
    super.initState();
    _loadToken();
    _fetchLogbooks();
    _logbookService.listenAndSync();
  }

  Future<void> _loadToken() async {
    _token = await AppStorage.getToken();
    if (mounted) setState(() {});
  }

  Future<void> _deleteLogbook(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Logbook'),
        content: const Text('Apakah Anda yakin ingin menghapus catatan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      await _logbookService.deleteLogbook(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logbook berhasil dihapus')),
        );
      }
      _fetchLogbooks();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus logbook: $e')),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchLogbooks() async {
    setState(() => _isLoading = true);
    try {
      final data = await _logbookService.getLogbooks();
      if (mounted) {
        setState(() {
          _logbooks = data['data'] ?? [];
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat logbook: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Harian'),
        backgroundColor: AppColors.surfaceContainerLowest,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: _fetchLogbooks,
            tooltip: 'Sinkronisasi',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _logbooks.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _fetchLogbooks,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _logbooks.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _logbooks[index];
                      return _buildLogbookCard(item);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const LogbookFormPage()),
          );
          if (result == true) {
            _fetchLogbooks(); // Refresh after adding
          }
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Isi Logbook'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book, size: 80, color: AppColors.outlineVariant),
          const SizedBox(height: 16),
          Text(
            'Belum ada logbook',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.outline,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Silakan tambah catatan harian Anda',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.outlineVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogbookCard(Map<String, dynamic> item) {
    final date = DateTime.tryParse(item['date'] ?? '') ?? DateTime.now();
    final formattedDate = DateFormat('dd MMM yyyy').format(date);
    final activity = item['activity'] ?? 'Tidak ada aktivitas';
    final isSynced = item['is_synced'] ?? true; // Default to true if coming from API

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
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    formattedDate,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(
                    isSynced ? Icons.cloud_done : Icons.cloud_upload_outlined,
                    size: 20,
                    color: isSynced ? AppColors.secondary : AppColors.outline,
                    semanticLabel: isSynced ? 'Tersinkronisasi' : 'Draft Offline',
                  ),
                  if (item['id'] != null && isSynced) ...[
                    const SizedBox(width: 8),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, size: 20, color: AppColors.outline),
                      onSelected: (value) async {
                        if (value == 'edit') {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LogbookFormPage(initialData: item),
                            ),
                          );
                          if (result == true) _fetchLogbooks();
                        } else if (value == 'delete') {
                          _deleteLogbook(item['id'] as int);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 20, color: AppColors.primary),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 20, color: AppColors.error),
                              SizedBox(width: 8),
                              Text('Hapus', style: TextStyle(color: AppColors.error)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
          const Divider(height: 24),
          if (item['photo_url'] != null && _token != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Image.network(
                item['photo_url'],
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                headers: {'Authorization': 'Bearer $_token'},
                errorBuilder: (context, error, stackTrace) => Container(
                  width: double.infinity,
                  height: 150,
                  color: AppColors.surfaceContainerLow,
                  child: const Center(
                    child: Icon(Icons.broken_image, size: 40, color: AppColors.outline),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            activity,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
