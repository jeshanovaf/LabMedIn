import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:labmedin/services/supabase_service.dart';

class TugasDetailPage extends StatefulWidget {
  final String tugasId;
  final String judulTugas;

  const TugasDetailPage({
    super.key,
    required this.tugasId,
    this.judulTugas = 'Detail Tugas',
  });

  @override
  State<TugasDetailPage> createState() => _TugasDetailPageState();
}

class _TugasDetailPageState extends State<TugasDetailPage> {
  final _service = SupabaseService();
  late Future<List<Map<String, dynamic>>> _futureSubmissions;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _futureSubmissions = _service.getTugasSubmissionByTugas(widget.tugasId);
    });
  }

  Future<void> _openFile(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak dapat membuka file: $url')),
        );
      }
    }
  }

  void _showGradingDialog(Map<String, dynamic> submission) {
    final id = submission['id'].toString();
    final currentNilai = submission['nilai']?.toString() ?? '';
    final currentFeedback = submission['feedback']?.toString() ?? '';
    final scheme = Theme.of(context).colorScheme;

    final nilaiController = TextEditingController(text: currentNilai);
    final feedbackController = TextEditingController(text: currentFeedback);

    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Beri Nilai & Feedback'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: nilaiController,
                  decoration: InputDecoration(
                    labelText: 'Nilai (0-100)',
                    filled: true,
                    fillColor: scheme.surfaceContainerLowest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: feedbackController,
                  decoration: InputDecoration(
                    labelText: 'Feedback (Opsional)',
                    filled: true,
                    fillColor: scheme.surfaceContainerLowest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final nilai = int.tryParse(nilaiController.text);
                  if (nilai == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nilai harus berupa angka')),
                    );
                    return;
                  }

                  Navigator.pop(ctx);
                  try {
                    await _service.updateTugasSubmission(
                      id: id,
                      nilai: nilai,
                      feedback: feedbackController.text,
                    );
                    _refresh();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Nilai disimpan')),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('Error: $e')));
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Simpan'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.judulTugas)),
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
          future: _futureSubmissions,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(child: Text('Error: ${snap.error}'));
            }
            final items = snap.data ?? [];
            if (items.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.assignment_outlined,
                      size: 48,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada mahasiswa yang mengumpulkan',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              itemCount: items.length,
              padding: const EdgeInsets.all(16),
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final s = items[i];
                final mahasiswa = s['mahasiswa'] ?? {};
                final nama =
                    mahasiswa['full_name'] ??
                    mahasiswa['email'] ??
                    'Mahasiswa Tidak Dikenal';
                final fileUrl = s['file_url']?.toString();
                final linkUrl = s['link_url']?.toString();
                final catatan = s['catatan']?.toString();
                final nilai = s['nilai'];
                final feedback = s['feedback']?.toString() ?? '';
                final submittedAt =
                    s['submitted_at'] != null
                        ? DateTime.parse(
                          s['submitted_at'],
                        ).toLocal().toString().split('.')[0]
                        : '-';

                return Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                nama.isNotEmpty ? nama[0].toUpperCase() : '?',
                                style: TextStyle(
                                  color: scheme.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nama,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    'Dikirim: $submittedAt',
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    nilai != null
                                        ? Colors.green.withValues(alpha: 0.1)
                                        : Colors.orange.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                nilai != null ? '$nilai' : 'Belum Dinilai',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color:
                                      nilai != null
                                          ? Colors.green
                                          : Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        if (catatan != null && catatan.isNotEmpty) ...[
                          Text(
                            'Catatan:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(catatan),
                          const SizedBox(height: 12),
                        ],
                        if (feedback.isNotEmpty) ...[
                          Text(
                            'Feedback:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: scheme.secondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            feedback,
                            style: const TextStyle(fontStyle: FontStyle.italic),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: [
                            if (fileUrl != null)
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _openFile(fileUrl),
                                  icon: const Icon(
                                    Icons.file_present,
                                    size: 18,
                                  ),
                                  label: const Text('Lampiran'),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            if (linkUrl != null) ...[
                              if (fileUrl != null) const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _openFile(linkUrl),
                                  icon: const Icon(Icons.link, size: 18),
                                  label: const Text('Link'),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _showGradingDialog(s),
                            icon: const Icon(Icons.edit),
                            label: Text(
                              nilai == null ? 'Beri Nilai' : 'Edit Nilai',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: scheme.primary,
                              foregroundColor: scheme.onPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
