import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'package:labmedin/features/mahasiswa/materi_detail_page.dart';
import 'package:labmedin/features/mahasiswa/tugas_submission_page.dart';
import 'package:labmedin/features/mahasiswa/kuis_tugas_page.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final _service = SupabaseService();
  late Future<List<Map<String, dynamic>>> _futureNotif;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _futureNotif = _service.getNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              scheme.surface,
              scheme.primary.withValues(alpha: 0.05),
              scheme.secondary.withValues(alpha: 0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _futureNotif,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final list = snapshot.data ?? [];
            if (list.isEmpty) {
              return const Center(
                child: Text(
                  'Belum ada notifikasi',
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }

            return ListView.separated(
              itemCount: list.length,
              padding: const EdgeInsets.all(16),
              separatorBuilder: (ctx, i) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = list[index];
                final isRead = item['is_read'] == true;
                final dateStr = item['created_at'] as String?;
                final date = dateStr != null
                    ? DateTime.tryParse(dateStr)
                    : null;

                return ListTile(
                  tileColor: isRead
                      ? null
                      : Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.05),
                  leading: CircleAvatar(
                    backgroundColor: _getColorByType(item['type']),
                    child: Icon(
                      _getIconByType(item['type']),
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    item['title'] ?? 'Notifikasi',
                    style: TextStyle(
                      fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(item['body'] ?? ''),
                      if (date != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('dd MMM yyyy, HH:mm').format(date),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                  onTap: () {
                    final type = item['type'];
                    final data = item['data'];
                    if (data == null) return;

                    if (type == 'materi') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MateriDetailPage(materi: data),
                        ),
                      );
                    } else if (type == 'tugas') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TugasSubmissionPage(tugas: data),
                        ),
                      );
                    } else if (type == 'kuis') {
                      final kode = data['kode'] as String?;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => KuisTugasPage(initialKode: kode),
                        ),
                      );
                    }
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Color _getColorByType(String? type) {
    switch (type) {
      case 'info':
        return Colors.blue;
      case 'reminder':
        return Colors.orange;
      case 'system':
        return Colors.red;
      case 'materi':
        return Colors.purple;
      case 'tugas':
        return Colors.green;
      case 'kuis':
        return Colors.orangeAccent;
      default:
        return Colors.grey;
    }
  }

  IconData _getIconByType(String? type) {
    switch (type) {
      case 'info':
        return Icons.info_outline;
      case 'reminder':
        return Icons.access_time;
      case 'system':
        return Icons.settings;
      case 'materi':
        return Icons.book;
      case 'tugas':
        return Icons.assignment;
      case 'kuis':
        return Icons.quiz;
      default:
        return Icons.notifications;
    }
  }
}
