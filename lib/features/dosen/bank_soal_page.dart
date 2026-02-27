import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'detail_kuis_page.dart';
import 'add_tugas_page.dart';

class BankSoalPage extends StatefulWidget {
  const BankSoalPage({super.key});

  @override
  State<BankSoalPage> createState() => _BankSoalPageState();
}

class _BankSoalPageState extends State<BankSoalPage> {
  final _service = SupabaseService();
  late Future<List<Map<String, dynamic>>> _futureKuis;
  late Future<List<Map<String, dynamic>>> _futureTugas;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _futureKuis = _service.getKuisByDosen();
      _futureTugas = _service.getTugasByDosen();
    });
  }

  void _showAddKuisDialog({Map<String, dynamic>? kuisToEdit}) {
    final judulController = TextEditingController(text: kuisToEdit?['judul']);
    final deskripsiController = TextEditingController(
      text: kuisToEdit?['deskripsi'],
    );
    final durasiController = TextEditingController(
      text: kuisToEdit != null
          ? kuisToEdit['durasi_total_menit'].toString()
          : '60',
    );
    String tipeKuis = kuisToEdit?['tipe'] ?? 'pg';
    String? selectedKelasId = kuisToEdit?['kelas_id'] != null
        ? kuisToEdit!['kelas_id'].toString()
        : null;
    DateTime? deadline;
    if (kuisToEdit != null && kuisToEdit['deadline'] != null) {
      deadline = DateTime.tryParse(kuisToEdit['deadline'])?.toLocal();
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (sbCtx, setState) {
          return AlertDialog(
            title: Text(kuisToEdit == null ? 'Buat Kuis Baru' : 'Edit Kuis'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: judulController,
                    decoration: const InputDecoration(labelText: 'Judul Kuis'),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: _service.getKelasByDosen(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const LinearProgressIndicator();
                      }
                      final classes = snapshot.data!;
                      return DropdownButtonFormField<String>(
                        key: ValueKey(selectedKelasId),
                        initialValue: selectedKelasId,
                        decoration: const InputDecoration(
                          labelText: 'Pilih Kelas (Opsional)',
                          helperText:
                              'Jika dipilih, nilai akan masuk ke buku nilai kelas ini.',
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Tidak Ada (Umum)'),
                          ),
                          ...classes.map(
                            (c) => DropdownMenuItem(
                              value: c['id'].toString(),
                              child: Text(c['nama'] ?? 'Kelas Tanpa Nama'),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          setState(() => selectedKelasId = val);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: tipeKuis,
                    decoration: const InputDecoration(labelText: 'Tipe Kuis'),
                    items: const [
                      DropdownMenuItem(
                        value: 'pg',
                        child: Text('Pilihan Ganda'),
                      ),
                      DropdownMenuItem(value: 'esai', child: Text('Esai')),
                      DropdownMenuItem(
                        value: 'campuran',
                        child: Text('Campuran'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => tipeKuis = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: deskripsiController,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: durasiController,
                    decoration: const InputDecoration(
                      labelText: 'Durasi Total (menit)',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final now = DateTime.now();
                      final pickedDate = await showDatePicker(
                        context: ctx,
                        initialDate: deadline ?? now,
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 365)),
                      );
                      if (pickedDate != null) {
                        if (!mounted) return;
                        final pickedTime = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay.fromDateTime(
                            deadline ??
                                DateTime(now.year, now.month, now.day, 23, 59),
                          ),
                        );
                        if (pickedTime != null) {
                          setState(() {
                            deadline = DateTime(
                              pickedDate.year,
                              pickedDate.month,
                              pickedDate.day,
                              pickedTime.hour,
                              pickedTime.minute,
                            );
                          });
                        }
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Deadline (Batas Waktu)',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        deadline != null
                            ? DateFormat(
                                'EEEE, d MMM yyyy HH:mm',
                                'id_ID',
                              ).format(deadline!)
                            : 'Belum diatur',
                        style: TextStyle(
                          color: deadline == null ? Colors.grey : Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (judulController.text.isNotEmpty) {
                    final nav = Navigator.of(context);
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      if (kuisToEdit == null) {
                        // CREATE
                        final newKuis = await _service.insertKuis(
                          judul: judulController.text,
                          tipe: tipeKuis,
                          deskripsi: deskripsiController.text,
                          durasi: int.tryParse(durasiController.text),
                          kelasId: selectedKelasId,
                          deadline: deadline,
                        );
                        if (mounted) {
                          nav.pop();
                          _refresh();
                          nav.push(
                            MaterialPageRoute(
                              builder: (_) => DetailKuisPage(
                                kuisId: newKuis['id'].toString(),
                                judulKuis: newKuis['judul'],
                                kodeKuis: newKuis['kode'],
                                tipeKuis: newKuis['tipe'],
                              ),
                            ),
                          );
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                'Kuis dibuat! Kode: ${newKuis['kode']}.',
                              ),
                            ),
                          );
                        }
                      } else {
                        // UPDATE
                        await _service.updateKuis(
                          id: kuisToEdit['id'].toString(),
                          judul: judulController.text,
                          tipe: tipeKuis,
                          deskripsi: deskripsiController.text,
                          durasi: int.tryParse(durasiController.text),
                          kelasId: selectedKelasId,
                          deadline: deadline,
                        );
                        if (mounted) {
                          nav.pop();
                          _refresh();
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Kuis berhasil diperbarui'),
                            ),
                          );
                        }
                      }
                    } catch (e) {
                      if (mounted) {
                        messenger.showSnackBar(
                          SnackBar(content: Text('Gagal menyimpan: $e')),
                        );
                      }
                    }
                  }
                },
                child: Text(kuisToEdit == null ? 'Buat' : 'Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddTugasDialog() {
    String? selectedKelasId;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Pilih Kelas untuk Tugas'),
            content: FutureBuilder<List<Map<String, dynamic>>>(
              future: _service.getKelasByDosen(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LinearProgressIndicator();
                }
                final classes = snapshot.data ?? [];
                if (classes.isEmpty) {
                  return const Text(
                    'Anda belum memiliki kelas. Buat kelas terlebih dahulu.',
                  );
                }
                return DropdownButtonFormField<String>(
                  initialValue: selectedKelasId,
                  hint: const Text('Pilih Kelas'),
                  items: classes
                      .map(
                        (c) => DropdownMenuItem(
                          value: c['id'].toString(),
                          child: Text(c['nama'] ?? 'Kelas Tanpa Nama'),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => selectedKelasId = val),
                );
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: selectedKelasId == null
                    ? null
                    : () async {
                        Navigator.pop(context);
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AddTugasPage(kelasId: selectedKelasId!),
                          ),
                        );
                        if (result == true) _refresh();
                      },
                child: const Text('Lanjut'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _deleteKuis(String id) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus Kuis?'),
        content: const Text('Semua soal di dalamnya akan terhapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await _service.deleteKuis(id);
        _refresh();
      } catch (e) {
        if (mounted) {
          messenger.showSnackBar(
            SnackBar(content: Text('Gagal menghapus kuis: $e')),
          );
        }
      }
    }
  }

  Future<void> _deleteTugas(String id) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus Tugas?'),
        content: const Text('Tugas ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await _service.deleteTugas(id);
        _refresh();
      } catch (e) {
        if (mounted) {
          messenger.showSnackBar(
            SnackBar(content: Text('Gagal menghapus tugas: $e')),
          );
        }
      }
    }
  }

  Future<void> _launch(String? url) async {
    if (url == null) return;
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildKuisList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _futureKuis,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return const Center(child: Text('Belum ada kuis.'));
        }
        return ListView.builder(
          itemCount: items.length,
          padding: const EdgeInsets.all(8),
          itemBuilder: (context, i) {
            final q = items[i];
            final id = q['id'].toString();
            final judul = q['judul']?.toString() ?? '(tanpa judul)';
            final kode = q['kode']?.toString() ?? '-';
            final tipe = q['tipe']?.toString() ?? 'Campuran';
            final kelasMap = q['kelas'] as Map?;
            final kelasNama = kelasMap != null ? kelasMap['nama'] : null;

            final deadlineStr = q['deadline'] as String?;
            String deadlineInfo = '';
            if (deadlineStr != null) {
              final dt = DateTime.tryParse(deadlineStr)?.toLocal();
              if (dt != null) {
                deadlineInfo =
                    ' | DL: ${DateFormat('d MMM HH:mm', 'id_ID').format(dt)}';
              }
            }

            return Card(
              child: ListTile(
                title: Text(
                  judul,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Kode: $kode | Tipe: $tipe ${kelasNama != null ? '| Kelas: $kelasNama' : ''}$deadlineInfo | ${q['deskripsi'] ?? ''}',
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailKuisPage(
                        kuisId: id,
                        judulKuis: judul,
                        kodeKuis: kode,
                        tipeKuis: q['tipe'],
                      ),
                    ),
                  );
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showAddKuisDialog(kuisToEdit: q),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteKuis(id),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTugasList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _futureTugas,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return const Center(child: Text('Belum ada tugas.'));
        }
        return ListView.builder(
          itemCount: items.length,
          padding: const EdgeInsets.all(8),
          itemBuilder: (context, i) {
            final t = items[i];
            final id = t['id'].toString();
            final judul = t['judul']?.toString() ?? '(tanpa judul)';
            final deskripsi = t['deskripsi']?.toString() ?? '-';
            final tipe = t['tipe'] ?? 'teks';
            final kelasId = t['kelas_id']?.toString() ?? '';

            final deadlineStr = t['deadline'] as String?;
            String deadlineInfo = '';
            if (deadlineStr != null) {
              final dt = DateTime.tryParse(deadlineStr)?.toLocal();
              if (dt != null) {
                deadlineInfo =
                    ' | DL: ${DateFormat('d MMM HH:mm', 'id_ID').format(dt)}';
              }
            }

            return Card(
              child: ListTile(
                leading: Icon(
                  tipe == 'file'
                      ? Icons.description
                      : tipe == 'link'
                      ? Icons.link
                      : Icons.assignment,
                ),
                title: Text(
                  judul,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Tipe: $tipe$deadlineInfo | $deskripsi',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () {
                  if (t['file_url'] != null) _launch(t['file_url']);
                  if (t['link_url'] != null) _launch(t['link_url']);
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AddTugasPage(kelasId: kelasId, tugasToEdit: t),
                          ),
                        );
                        if (result == true) _refresh();
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteTugas(id),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bank Soal & Tugas'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Kuis (Soal)'),
              Tab(text: 'Tugas'),
            ],
          ),
        ),
        body: TabBarView(children: [_buildKuisList(), _buildTugasList()]),
        floatingActionButton: Builder(
          builder: (context) {
            return FloatingActionButton(
              onPressed: () {
                final index = DefaultTabController.of(context).index;
                if (index == 0) {
                  _showAddKuisDialog();
                } else {
                  _showAddTugasDialog();
                }
              },
              child: const Icon(Icons.add),
            );
          },
        ),
      ),
    );
  }
}
