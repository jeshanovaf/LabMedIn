import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:labmedin/services/supabase_service.dart';

class PenilaianPage extends StatelessWidget {
  const PenilaianPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ruang Penilaian'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Tugas'),
              Tab(text: 'Kuis Essay'),
              Tab(text: 'Praktikum'),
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
          child: const TabBarView(
            children: [_TugasTab(), _KuisEssayTab(), _PraktikumTab()],
          ),
        ),
      ),
    );
  }
}

class _PraktikumTab extends StatefulWidget {
  const _PraktikumTab();

  @override
  State<_PraktikumTab> createState() => _PraktikumTabState();
}

class _PraktikumTabState extends State<_PraktikumTab> {
  final _service = SupabaseService();
  String? _selectedKelasId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // 1. Pilih Kelas
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _service.getKelasByDosen(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const LinearProgressIndicator();
              final classes = snapshot.data!;
              return DropdownButtonFormField<String>(
                initialValue: _selectedKelasId,
                decoration: InputDecoration(
                  labelText: 'Pilih Kelas',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
                items: classes
                    .map(
                      (c) => DropdownMenuItem(
                        value: c['id'].toString(),
                        child: Text(c['nama'] ?? '-'),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedKelasId = val;
                  });
                },
              );
            },
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          // 2. List Submissions
          if (_selectedKelasId != null)
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _service.getPraktikumSubmissionByKelas(
                  _selectedKelasId!,
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.science_outlined,
                            size: 48,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada laporan praktikum',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final submissions = snapshot.data!;
                  return ListView.separated(
                    itemCount: submissions.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final sub = submissions[index];
                      final mhs = sub['mahasiswa'] ?? {};
                      final name =
                          mhs['full_name'] ?? mhs['email'] ?? 'Mahasiswa';
                      final judul = sub['judul'] ?? 'Tanpa Judul';
                      final modul = sub['modul'] ?? '-';
                      final nilai = sub['nilai'];
                      final fotoUrl = sub['foto_mikroskop_url'];
                      final ssUrl = sub['screenshot_simulator_url'];

                      final scheme = Theme.of(context).colorScheme;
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
                                      name.isNotEmpty
                                          ? name[0].toUpperCase()
                                          : '?',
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          '$judul ($modul)',
                                          style: TextStyle(
                                            color: scheme.onSurfaceVariant,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Badge Status Nilai
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: nilai != null
                                      ? Colors.green.withValues(alpha: 0.1)
                                      : Colors.orange.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  nilai != null
                                      ? 'Sudah Dinilai: $nilai'
                                      : 'Belum Dinilai',
                                  style: TextStyle(
                                    color: nilai != null
                                        ? Colors.green
                                        : Colors.orange,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  if (fotoUrl != null)
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            launchUrl(Uri.parse(fotoUrl)),
                                        icon: const Icon(Icons.image),
                                        label: const Text('Foto'),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (fotoUrl != null && ssUrl != null)
                                    const SizedBox(width: 8),
                                  if (ssUrl != null)
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            launchUrl(Uri.parse(ssUrl)),
                                        icon: const Icon(Icons.screenshot),
                                        label: const Text('SS Simulator'),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => _showGradingDialog(sub),
                                  icon: const Icon(Icons.edit_note),
                                  label: Text(
                                    nilai == null
                                        ? 'Beri Nilai & Feedback'
                                        : 'Edit Nilai',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: scheme.primary,
                                    foregroundColor: scheme.onPrimary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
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
        ],
      ),
    );
  }

  void _showGradingDialog(Map<String, dynamic> submission) {
    final scheme = Theme.of(context).colorScheme;
    final nilaiCtrl = TextEditingController(
      text: submission['nilai']?.toString() ?? '',
    );
    final feedbackCtrl = TextEditingController(
      text: submission['feedback'] ?? '',
    );

    // Extract detailed data
    final kotak1 = submission['kotak_1'] ?? 0;
    final kotak2 = submission['kotak_2'] ?? 0;
    final kotak3 = submission['kotak_3'] ?? 0;
    final kotak4 = submission['kotak_4'] ?? 0;
    final totalSel = submission['total_sel'] ?? 0;
    final faktor = submission['faktor_pengenceran'] ?? 0;
    final volume = submission['volume_kamar_hitung'] ?? 0;
    final hasil = submission['hasil_akhir'] ?? 0;
    final catatan = submission['catatan'] ?? '-';
    final kesimpulan = submission['kesimpulan'] ?? '-';
    final fotoUrl = submission['foto_mikroskop_url'];
    final ssUrl = submission['screenshot_simulator_url'];

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Detail & Penilaian Praktikum'),
        scrollable: true,
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Data Section
              Text(
                'Data Perhitungan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Table(
                border: TableBorder.all(color: scheme.outlineVariant),
                columnWidths: const {
                  0: FlexColumnWidth(2),
                  1: FlexColumnWidth(1),
                },
                children: [
                  _buildTableRow('Kotak 1', '$kotak1'),
                  _buildTableRow('Kotak 2', '$kotak2'),
                  _buildTableRow('Kotak 3', '$kotak3'),
                  _buildTableRow('Kotak 4', '$kotak4'),
                  _buildTableRow('Total Sel', '$totalSel'),
                  _buildTableRow('Faktor Pengenceran', '$faktor'),
                  _buildTableRow('Vol. Kamar Hitung', '$volume'),
                  _buildTableRow('Hasil Akhir', '$hasil', isBold: true),
                ],
              ),
              const SizedBox(height: 16),

              // Notes Section
              Text(
                'Catatan & Kesimpulan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              _buildLabel('Catatan:'),
              Text(catatan),
              const SizedBox(height: 8),
              _buildLabel('Kesimpulan:'),
              Text(kesimpulan),
              const SizedBox(height: 16),

              // Images Section
              if (fotoUrl != null || ssUrl != null) ...[
                Text(
                  'Lampiran',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (fotoUrl != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.image, size: 16),
                          label: const Text(
                            'Foto',
                            style: TextStyle(fontSize: 12),
                          ),
                          onPressed: () => launchUrl(Uri.parse(fotoUrl)),
                        ),
                      ),
                    if (fotoUrl != null && ssUrl != null)
                      const SizedBox(width: 8),
                    if (ssUrl != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.screenshot, size: 16),
                          label: const Text(
                            'Simulator',
                            style: TextStyle(fontSize: 12),
                          ),
                          onPressed: () => launchUrl(Uri.parse(ssUrl)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],

              const Divider(),
              const SizedBox(height: 16),

              // Grading Section
              Text(
                'Input Nilai',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nilaiCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nilai (0-100)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: feedbackCtrl,
                decoration: const InputDecoration(
                  labelText: 'Feedback',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(context);
              final n = int.tryParse(nilaiCtrl.text);
              if (n == null) return;

              await _service.updatePraktikumSubmission(
                id: submission['id'],
                nilai: n,
                feedback: feedbackCtrl.text,
              );
              if (mounted) {
                nav.pop();
                setState(() {}); // Refresh
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  TableRow _buildTableRow(String label, String value, {bool isBold = false}) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            label,
            style: isBold ? const TextStyle(fontWeight: FontWeight.bold) : null,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            value,
            style: isBold ? const TextStyle(fontWeight: FontWeight.bold) : null,
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 12,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _TugasTab extends StatefulWidget {
  const _TugasTab();

  @override
  State<_TugasTab> createState() => _TugasTabState();
}

class _TugasTabState extends State<_TugasTab> {
  final _service = SupabaseService();
  String? _selectedKelasId;
  String? _selectedTugasId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // 1. Pilih Kelas
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _service.getKelasByDosen(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const LinearProgressIndicator();
              final classes = snapshot.data!;
              return DropdownButtonFormField<String>(
                initialValue: _selectedKelasId,
                decoration: InputDecoration(
                  labelText: 'Pilih Kelas',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
                items: classes
                    .map(
                      (c) => DropdownMenuItem(
                        value: c['id'].toString(),
                        child: Text(c['nama'] ?? '-'),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedKelasId = val;
                    _selectedTugasId = null; // Reset tugas
                  });
                },
              );
            },
          ),
          const SizedBox(height: 16),

          // 2. Pilih Tugas (if Kelas selected)
          if (_selectedKelasId != null)
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _service.getTugasByKelas(_selectedKelasId!),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const LinearProgressIndicator();
                final tugasList = snapshot.data!;
                if (tugasList.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('Belum ada tugas di kelas ini'),
                  );
                }

                return DropdownButtonFormField<String>(
                  initialValue: _selectedTugasId,
                  decoration: InputDecoration(
                    labelText: 'Pilih Tugas',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                  items: tugasList
                      .map(
                        (t) => DropdownMenuItem(
                          value: t['id'].toString(),
                          child: Text(t['judul'] ?? '-'),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    setState(() => _selectedTugasId = val);
                  },
                );
              },
            ),

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          // 3. List Submissions
          if (_selectedTugasId != null)
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _service.getTugasSubmissionByTugas(_selectedTugasId!),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.assignment_outlined,
                            size: 48,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada pengumpulan tugas',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final submissions = snapshot.data!;
                  return ListView.separated(
                    itemCount: submissions.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final sub = submissions[index];
                      final mhs = sub['mahasiswa'] ?? {};
                      final name =
                          mhs['full_name'] ?? mhs['email'] ?? 'Mahasiswa';
                      final fileUrl = sub['file_url'];
                      final linkUrl = sub['link_url'];
                      final nilai = sub['nilai'];
                      // final feedback = sub['feedback']; // Unused locally but available

                      final scheme = Theme.of(context).colorScheme;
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
                                      name.isNotEmpty
                                          ? name[0].toUpperCase()
                                          : '?',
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: nilai != null
                                                ? Colors.green.withValues(
                                                    alpha: 0.1,
                                                  )
                                                : Colors.orange.withValues(
                                                    alpha: 0.1,
                                                  ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            nilai != null
                                                ? 'Sudah Dinilai: $nilai'
                                                : 'Belum Dinilai',
                                            style: TextStyle(
                                              color: nilai != null
                                                  ? Colors.green
                                                  : Colors.orange,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  if (fileUrl != null &&
                                      fileUrl.toString().isNotEmpty)
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            launchUrl(Uri.parse(fileUrl)),
                                        icon: const Icon(Icons.file_present),
                                        label: const Text('Lihat File'),
                                        style: OutlinedButton.styleFrom(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (linkUrl != null &&
                                      linkUrl.toString().isNotEmpty) ...[
                                    if (fileUrl != null)
                                      const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            launchUrl(Uri.parse(linkUrl)),
                                        icon: const Icon(Icons.link),
                                        label: const Text('Buka Link'),
                                        style: OutlinedButton.styleFrom(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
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
                                  onPressed: () => _showGradingDialog(sub),
                                  icon: const Icon(Icons.edit_note),
                                  label: Text(
                                    nilai == null
                                        ? 'Beri Nilai & Feedback'
                                        : 'Edit Nilai',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: scheme.primary,
                                    foregroundColor: scheme.onPrimary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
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
        ],
      ),
    );
  }

  void _showGradingDialog(Map<String, dynamic> submission) {
    final scheme = Theme.of(context).colorScheme;
    final nilaiCtrl = TextEditingController(
      text: submission['nilai']?.toString() ?? '',
    );
    final feedbackCtrl = TextEditingController(
      text: submission['feedback'] ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Input Nilai & Feedback'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: nilaiCtrl,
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
            const SizedBox(height: 16),
            TextField(
              controller: feedbackCtrl,
              decoration: InputDecoration(
                labelText: 'Feedback',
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
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(context);
              final n = int.tryParse(nilaiCtrl.text);
              if (n == null) return;

              await _service.updateTugasSubmission(
                id: submission['id'],
                nilai: n,
                feedback: feedbackCtrl.text,
              );
              if (mounted) {
                nav.pop();
                setState(() {}); // Refresh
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
}

class _KuisEssayTab extends StatefulWidget {
  const _KuisEssayTab();

  @override
  State<_KuisEssayTab> createState() => _KuisEssayTabState();
}

class _KuisEssayTabState extends State<_KuisEssayTab> {
  final _service = SupabaseService();
  String? _selectedKuisId;

  @override
  Widget build(BuildContext buildCtx) {
    final scheme = Theme.of(buildCtx).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _service.getKuisByDosen(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const LinearProgressIndicator();
              final quizzes = snapshot.data!;
              return DropdownButtonFormField<String>(
                initialValue: _selectedKuisId,
                decoration: InputDecoration(
                  labelText: 'Pilih Kuis',
                  filled: true,
                  fillColor: scheme.surfaceContainerLowest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: scheme.primary),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
                items: quizzes
                    .map(
                      (q) => DropdownMenuItem(
                        value: q['id'].toString(),
                        child: Text(
                          '${q['judul']} (${q['kelas']?['nama'] ?? 'Umum'})',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  setState(() => _selectedKuisId = val);
                },
              );
            },
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          if (_selectedKuisId != null)
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _service.getKuisWithEssayAnswers(_selectedKuisId!),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.quiz_outlined,
                            size: 48,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada jawaban essay untuk dinilai',
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    );
                  }

                  final submissions = snapshot.data!;
                  return ListView.separated(
                    itemCount: submissions.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final sub = submissions[index];
                      final mhs = sub['mahasiswa'] ?? {};
                      final name =
                          mhs['full_name'] ?? mhs['email'] ?? 'Mahasiswa';
                      final totalNilai = sub['total_nilai'];
                      final essayAnswers = sub['essay_answers'] as List;

                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: scheme.outlineVariant),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ExpansionTile(
                          backgroundColor: Colors.transparent,
                          collapsedBackgroundColor: Colors.transparent,
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.person,
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                          title: Text(
                            name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Total Nilai Sementara: $totalNilai',
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                          children: essayAnswers.map<Widget>((ans) {
                            final soal = ans['soal'];
                            final pertanyaan = soal['pertanyaan'];
                            final jawaban = ans['jawaban_mahasiswa'];
                            final poin = ans['poin_diperoleh'];
                            final bobot = soal['bobot'];

                            return Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  top: BorderSide(color: scheme.outlineVariant),
                                ),
                              ),
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Q: $pertanyaan',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: scheme.surfaceContainerHighest
                                          .withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      jawaban ?? '-',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: scheme.primaryContainer,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          'Poin: $poin / $bobot',
                                          style: TextStyle(
                                            color: scheme.onPrimaryContainer,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      TextButton.icon(
                                        onPressed: () => _showEssayGradeDialog(
                                          ans,
                                          sub['id'],
                                          bobot,
                                        ),
                                        icon: const Icon(Icons.star_border),
                                        label: const Text('Beri Nilai'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _showEssayGradeDialog(
    Map<String, dynamic> answerDetail,
    String hasilKuisId,
    int maxPoin,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final poinCtrl = TextEditingController(
      text: answerDetail['poin_diperoleh']?.toString() ?? '0',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nilai Jawaban Essay'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: poinCtrl,
              decoration: InputDecoration(
                labelText: 'Poin (Max: $maxPoin)',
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
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(context);
              final n = int.tryParse(poinCtrl.text);
              if (n == null) return;
              if (n > maxPoin) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Poin melebihi bobot soal')),
                );
                return;
              }

              await _service.updateEssayGrade(
                detailId: answerDetail['id'],
                poin: n,
                hasilKuisId: hasilKuisId,
              );

              if (mounted) {
                nav.pop();
                setState(() {}); // Refresh list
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
}
