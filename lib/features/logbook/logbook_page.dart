import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../shared/theme/app_theme.dart';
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

  @override
  void initState() {
    super.initState();
    _fetchLogbooks();
    _logbookService.listenAndSync();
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
    final theme = Theme.of(context);
    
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
              Icon(
                isSynced ? Icons.cloud_done : Icons.cloud_upload_outlined,
                size: 20,
                color: isSynced ? AppColors.secondary : AppColors.outline,
                semanticLabel: isSynced ? 'Tersinkronisasi' : 'Draft Offline',
              ),
            ],
          ),
          const Divider(height: 24),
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
