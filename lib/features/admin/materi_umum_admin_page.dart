import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'add_materi_umum_page.dart';

class MateriUmumAdminPage extends StatefulWidget {
  const MateriUmumAdminPage({super.key});

  @override
  State<MateriUmumAdminPage> createState() => _MateriUmumAdminPageState();
}

class _MateriUmumAdminPageState extends State<MateriUmumAdminPage> {
  final _service = SupabaseService();
  late Future<List<Map<String, dynamic>>> _futureMateri;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _futureMateri = _service.getMateriUmum();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Materi Umum (Admin)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddMateriUmumPage()),
              );
              if (result == true) {
                _loadData();
              }
            },
          ),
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
          future: _futureMateri,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return const Center(child: Text('Gagal memuat materi'));
            }
            final items = snap.data ?? [];
            if (items.isEmpty) {
              return const Center(child: Text('Belum ada materi umum'));
            }
            return ListView.builder(
              itemCount: items.length,
              padding: const EdgeInsets.all(8),
              itemBuilder: (context, i) {
                final m = items[i];
                final id = m['id'].toString();
                final judul = m['judul']?.toString() ?? '(tanpa judul)';
                final deskripsi = m['deskripsi']?.toString() ?? '';
                final tipe = m['tipe']?.toString() ?? 'teks';

                IconData iconData = Icons.article;
                if (tipe == 'file') iconData = Icons.attach_file;
                if (tipe == 'link') iconData = Icons.link;

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: scheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      backgroundColor: scheme.primary.withValues(alpha: 0.1),
                      child: Icon(iconData, color: scheme.primary),
                    ),
                    title: Text(
                      judul,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        deskripsi,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: scheme.primary),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddMateriUmumPage(materiToEdit: m),
                              ),
                            );
                            if (result == true) {
                              _loadData();
                            }
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: scheme.error),
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (c) {
                                final scheme = Theme.of(c).colorScheme;
                                return AlertDialog(
                                  title: const Text('Hapus Materi?'),
                                  content: const Text(
                                    'Materi ini akan dihapus permanen.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(c, false),
                                      child: const Text('Batal'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(c, true),
                                      child: Text(
                                        'Hapus',
                                        style: TextStyle(color: scheme.error),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );

                            if (confirm == true) {
                              await _service.deleteMateriUmum(id);
                              if (mounted) {
                                messenger.showSnackBar(
                                  const SnackBar(content: Text('Materi dihapus')),
                                );
                                _loadData();
                              }
                            }
                          },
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
