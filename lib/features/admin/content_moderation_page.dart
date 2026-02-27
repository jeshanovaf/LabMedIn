import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'package:url_launcher/url_launcher.dart';

class ContentModerationPage extends StatefulWidget {
  const ContentModerationPage({super.key});

  @override
  State<ContentModerationPage> createState() => _ContentModerationPageState();
}

class _ContentModerationPageState extends State<ContentModerationPage> {
  final SupabaseService _service = SupabaseService();

  Future<List<Map<String, dynamic>>>? _materiFuture;
  Future<List<Map<String, dynamic>>>? _kuisFuture;
  Future<List<Map<String, dynamic>>>? _tugasFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _materiFuture = _service.getMateri();
      _kuisFuture = _service.getAllKuis();
      _tugasFuture = _service.getAllTugas();
    });
  }

  Future<void> _launch(String? url) async {
    if (url == null) return;
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showMateriDetail(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item['judul'] ?? 'Detail Materi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Deskripsi: ${item['deskripsi'] ?? '-'}'),
            const SizedBox(height: 8),
            Text('Tipe: ${item['tipe'] ?? '-'}'),
            if (item['file_url'] != null || item['link_url'] != null) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _launch(item['file_url'] ?? item['link_url']),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Buka Konten'),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showKuisDetail(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item['judul'] ?? 'Detail Kuis'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Deskripsi: ${item['deskripsi'] ?? '-'}'),
              Text('Durasi: ${item['durasi_total_menit']} menit'),
              const Divider(),
              const Text(
                'Daftar Soal:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _service.getSoalByKuis(item['id']),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final soalList = snapshot.data ?? [];
                    if (soalList.isEmpty) return const Text('Belum ada soal');
                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: soalList.length,
                      itemBuilder: (ctx, idx) {
                        final s = soalList[idx];
                        return ListTile(
                          title: Text('${idx + 1}. ${s['pertanyaan']}'),
                          subtitle: Text(
                            'Tipe: ${s['tipe']} | Bobot: ${s['bobot']}',
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showTugasDetail(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item['judul'] ?? 'Detail Tugas'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Deskripsi: ${item['deskripsi'] ?? '-'}'),
            const SizedBox(height: 8),
            Text('Tipe: ${item['tipe'] ?? '-'}'),
            if (item['file_url'] != null || item['link_url'] != null) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _launch(item['file_url'] ?? item['link_url']),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Buka Konten'),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kurasi Konten'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Materi'),
              Tab(text: 'Kuis'),
              Tab(text: 'Tugas'),
            ],
          ),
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
          child: TabBarView(
            children: [_buildMateriList(), _buildKuisList(), _buildTugasList()],
          ),
        ),
      ),
    );
  }

  Widget _buildMateriList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _materiFuture,
      builder: (context, snapshot) {
        final scheme = Theme.of(context).colorScheme;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final data = snapshot.data ?? [];
        if (data.isEmpty) {
          return const Center(child: Text('Tidak ada materi'));
        }
        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                onTap: () => _showMateriDetail(item),
                leading: Icon(Icons.book, color: scheme.primary),
                title: Text(item['judul'] ?? 'Tanpa Judul'),
                subtitle: Text(item['deskripsi'] ?? '...'),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildKuisList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _kuisFuture,
      builder: (context, snapshot) {
        final scheme = Theme.of(context).colorScheme;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final data = snapshot.data ?? [];
        if (data.isEmpty) {
          return const Center(child: Text('Tidak ada kuis'));
        }
        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];
            final creator = item['profiles']?['full_name'] ?? 'Unknown';
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                onTap: () => _showKuisDetail(item),
                leading: Icon(Icons.quiz, color: scheme.secondary),
                title: Text(item['judul'] ?? 'Tanpa Judul'),
                subtitle: Text('Dosen: $creator'),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTugasList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _tugasFuture,
      builder: (context, snapshot) {
        final scheme = Theme.of(context).colorScheme;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final data = snapshot.data ?? [];
        if (data.isEmpty) {
          return const Center(child: Text('Tidak ada tugas'));
        }
        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];
            final creator = item['profiles']?['full_name'] ?? 'Unknown';
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                onTap: () => _showTugasDetail(item),
                leading: Icon(Icons.assignment, color: scheme.primary),
                title: Text(item['judul'] ?? 'Tanpa Judul'),
                subtitle: Text('Dosen: $creator'),
              ),
            );
          },
        );
      },
    );
  }
}
