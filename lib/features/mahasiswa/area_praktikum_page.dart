import 'package:flutter/material.dart';
import 'package:labmedin/features/mahasiswa/input_praktikum_page.dart';
import 'package:labmedin/services/supabase_service.dart';

class AreaPraktikumPage extends StatefulWidget {
  const AreaPraktikumPage({super.key});

  @override
  State<AreaPraktikumPage> createState() => _AreaPraktikumPageState();
}

class _AreaPraktikumPageState extends State<AreaPraktikumPage> {
  final _service = SupabaseService();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Area Praktikum')),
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
          future: _service.getPraktikumSubmission(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final items = snapshot.data ?? [];
            if (items.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.science, size: 64, color: scheme.outline),
                    const SizedBox(height: 16),
                    const Text('Belum ada laporan praktikum.'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _openInputPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: scheme.primary,
                        foregroundColor: scheme.onPrimary,
                      ),
                      child: const Text('Mulai Praktikum Baru'),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = items[index];
                final status = item['status'] ?? 'draft';
                final color = status == 'submitted'
                    ? Colors.blue
                    : (status == 'graded' ? Colors.green : Colors.grey);

                return Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.assignment, color: color),
                    ),
                    title: Text(
                      item['judul'] ?? 'Tanpa Judul',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          '${item['modul'] ?? '-'} • ${item['kesimpulan'] ?? '-'}',
                        ),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          status.toUpperCase(),
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        if (item['nilai'] != null)
                          Text(
                            'Nilai: ${item['nilai']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                      ],
                    ),
                    onTap: () => _openInputPage(existingItem: item),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openInputPage(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openInputPage({Map<String, dynamic>? existingItem}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InputPraktikumPage(initialData: existingItem),
      ),
    );
    if (result == true) {
      setState(() {}); // Refresh list
    }
  }
}
