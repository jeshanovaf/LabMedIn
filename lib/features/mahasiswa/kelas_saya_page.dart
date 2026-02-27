import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'kelas_join_page.dart';
import 'kelas_detail_page.dart';

class KelasSayaPage extends StatefulWidget {
  const KelasSayaPage({super.key});

  @override
  State<KelasSayaPage> createState() => _KelasSayaPageState();
}

class _KelasSayaPageState extends State<KelasSayaPage> {
  final SupabaseService _service = SupabaseService();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelas Saya'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KelasJoinPage()),
              ).then((_) {
                // Refresh list when returning from join page
                setState(() {});
              });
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
          future: _service.getKelasByMahasiswa(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(child: Text('Error: ${snap.error}'));
            }
            final items = snap.data ?? [];
            if (items.isEmpty) {
              return RefreshIndicator(
                onRefresh: () async {
                  setState(() {});
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 200),
                    Center(child: Text('Belum bergabung dengan kelas apapun.')),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                setState(() {});
              },
              child: ListView.separated(
                itemCount: items.length,
                padding: const EdgeInsets.all(16),
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final k = items[i];
                  // Nested object access because of new query structure
                  final kelasObj = k['kelas'] as Map<String, dynamic>? ?? {};
                  final nama =
                      kelasObj['nama']?.toString() ?? 'Kelas Tanpa Nama';
                  final jadwal = kelasObj['jadwal']?.toString() ?? '-';
                  final kelasId = k['kelas_id']?.toString() ?? '';

                  final dosenObj =
                      kelasObj['dosen'] as Map<String, dynamic>? ?? {};
                  final dosenName =
                      dosenObj['full_name']?.toString() ??
                      dosenObj['email']?.toString() ??
                      'Dosen';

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
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.class_, color: scheme.onPrimaryContainer),
                      ),
                      title: Text(
                        nama,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('Dosen: $dosenName'),
                          Text('Jadwal: $jadwal'),
                        ],
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => KelasDetailPage(kelasId: kelasId),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
