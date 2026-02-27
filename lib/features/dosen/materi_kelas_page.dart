import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'add_materi_page.dart';

class MateriKelasPage extends StatefulWidget {
  final String kelasId;
  const MateriKelasPage({super.key, required this.kelasId});

  @override
  State<MateriKelasPage> createState() => _MateriKelasPageState();
}

class _MateriKelasPageState extends State<MateriKelasPage> {
  final _service = SupabaseService();
  late Future<List<Map<String, dynamic>>> _futureMateri;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _futureMateri = _service.getMateriByKelas(widget.kelasId);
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
      appBar: AppBar(title: const Text('Materi Kelas')),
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
          future: _futureMateri,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(child: Text('Error: ${snap.error}'));
            }
            final items = snap.data ?? [];
            if (items.isEmpty) {
              return const Center(child: Text('Belum ada materi'));
            }

            return ListView.separated(
              itemCount: items.length,
              padding: const EdgeInsets.all(16),
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final m = items[i];
                final judul = m['judul']?.toString() ?? '';
                final deskripsi = m['deskripsi']?.toString() ?? '';
                final tipe = m['tipe']?.toString() ?? 'teks';
                final fileUrl = m['file_url']?.toString();
                final linkUrl = m['link_url']?.toString();

                IconData icon;
                Color color;
                VoidCallback? onTap;

                if (tipe == 'file') {
                  icon = Icons.description;
                  color = const Color(0xFFA88AED); // Indigo
                  onTap = () => _openLink(fileUrl);
                } else if (tipe == 'link') {
                  icon = Icons.link;
                  color = const Color(0xFF9E9D24); // Darker Pear
                  onTap = () => _openLink(linkUrl);
                } else {
                  icon = Icons.article;
                  color = scheme.primary;
                  onTap = null;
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
                                      onTap: onTap,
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
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              icon: const Icon(Icons.edit, size: 18),
                              label: const Text('Edit'),
                              style: TextButton.styleFrom(
                                foregroundColor: scheme.primary,
                              ),
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => AddMateriPage(
                                          kelasId: widget.kelasId,
                                          materiToEdit: m,
                                        ),
                                  ),
                                );
                                if (result == true) {
                                  _refresh();
                                }
                              },
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              icon: const Icon(Icons.delete, size: 18),
                              label: const Text('Hapus'),
                              style: TextButton.styleFrom(
                                foregroundColor: scheme.error,
                              ),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder:
                                      (ctx) => AlertDialog(
                                        title: const Text('Hapus Materi?'),
                                        content: const Text(
                                          'Materi ini akan dihapus permanen.',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed:
                                                () => Navigator.pop(ctx, false),
                                            child: const Text('Batal'),
                                          ),
                                          TextButton(
                                            onPressed:
                                                () => Navigator.pop(ctx, true),
                                            child: const Text('Hapus'),
                                          ),
                                        ],
                                      ),
                                );
                                if (confirm == true) {
                                  await _service.deleteMateri(
                                    m['id'].toString(),
                                  );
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
              builder: (_) => AddMateriPage(kelasId: widget.kelasId),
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
