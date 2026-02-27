import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'add_tugas_page.dart';
import 'tugas_detail_page.dart';

class TugasKelasPage extends StatefulWidget {
  final String kelasId;
  const TugasKelasPage({super.key, required this.kelasId});

  @override
  State<TugasKelasPage> createState() => _TugasKelasPageState();
}

class _TugasKelasPageState extends State<TugasKelasPage> {
  final _service = SupabaseService();
  late Future<List<Map<String, dynamic>>> _futureTugas;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _futureTugas = _service.getTugasByKelas(widget.kelasId);
    });
  }

  Future<void> _openLink(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak dapat membuka link: $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Tugas Kelas')),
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
          future: _futureTugas,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(child: Text('Error: ${snap.error}'));
            }
            final items = snap.data ?? [];
            if (items.isEmpty) {
              return const Center(child: Text('Belum ada tugas'));
            }

            return ListView.separated(
              itemCount: items.length,
              padding: const EdgeInsets.all(16),
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final t = items[i];
                final id = t['id'].toString();
                final judul = t['judul']?.toString() ?? '';
                final deskripsi = t['deskripsi']?.toString() ?? '';
                final tipe = t['tipe']?.toString() ?? 'teks';
                final fileUrl = t['file_url']?.toString();
                final linkUrl = t['link_url']?.toString();

                IconData icon;
                Color color;
                VoidCallback? onAttachmentTap;

                if (tipe == 'file') {
                  icon = Icons.description;
                  color = scheme.primary;
                  onAttachmentTap = () => _openLink(fileUrl);
                } else if (tipe == 'link') {
                  icon = Icons.link;
                  color = const Color(0xFF9E9D24); // Darker Pear
                  onAttachmentTap = () => _openLink(linkUrl);
                } else {
                  icon = Icons.assignment;
                  color = scheme.primary;
                  onAttachmentTap = null;
                }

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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(icon, color: color),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    judul,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (deskripsi.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      deskripsi,
                                      style: TextStyle(
                                        color: scheme.onSurfaceVariant,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                  if (tipe != 'teks') ...[
                                    const SizedBox(height: 8),
                                    InkWell(
                                      onTap: onAttachmentTap,
                                      borderRadius: BorderRadius.circular(4),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 4,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              tipe == 'file'
                                                  ? Icons.download
                                                  : Icons.open_in_new,
                                              size: 14,
                                              color: color,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              tipe == 'file'
                                                  ? 'Unduh Lampiran'
                                                  : 'Buka Link',
                                              style: TextStyle(
                                                color: color,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.list_alt, size: 16),
                                label: const Text('Submission'),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TugasDetailPage(
                                        tugasId: id,
                                        judulTugas: judul,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.edit, size: 20),
                              tooltip: 'Edit',
                              style: IconButton.styleFrom(
                                foregroundColor: scheme.primary,
                                backgroundColor: scheme.primary.withValues(
                                  alpha: 0.1,
                                ),
                              ),
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddTugasPage(
                                      kelasId: widget.kelasId,
                                      tugasToEdit: t,
                                    ),
                                  ),
                                );
                                if (result == true) {
                                  _refresh();
                                }
                              },
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete, size: 20),
                              tooltip: 'Hapus',
                              style: IconButton.styleFrom(
                                foregroundColor: scheme.error,
                                backgroundColor: scheme.error.withValues(
                                  alpha: 0.1,
                                ),
                              ),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Hapus Tugas?'),
                                    content: const Text(
                                      'Tugas ini akan dihapus permanen.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Batal'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Hapus'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await _service.deleteTugas(id);
                                  _refresh();
                                }
                              },
                            ),
                          ],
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
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddTugasPage(kelasId: widget.kelasId),
            ),
          );
          if (result == true) {
            _refresh();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
