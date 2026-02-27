import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';

class DetailKuisPage extends StatefulWidget {
  final String kuisId;
  final String judulKuis;
  final String? kodeKuis;
  final String? tipeKuis; // pg, esai, campuran

  const DetailKuisPage({
    super.key,
    required this.kuisId,
    required this.judulKuis,
    this.kodeKuis,
    this.tipeKuis,
  });

  @override
  State<DetailKuisPage> createState() => _DetailKuisPageState();
}

class _DetailKuisPageState extends State<DetailKuisPage> {
  final _service = SupabaseService();
  late Future<List<Map<String, dynamic>>> _futureSoal;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _futureSoal = _service.getSoalByKuis(widget.kuisId);
    });
  }

  void _showAddSoalDialog({Map<String, dynamic>? soalToEdit}) {
    showDialog(
      context: context,
      builder: (context) => AddSoalDialog(
        kuisId: widget.kuisId,
        onSuccess: _refresh,
        initialTipe: widget.tipeKuis,
        soalToEdit: soalToEdit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.judulKuis),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Kode: ${widget.kodeKuis ?? '-'}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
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
          future: _futureSoal,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final items = snap.data ?? [];
            if (items.isEmpty) {
              return const Center(child: Text('Belum ada soal.'));
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final s = items[i];
                final isPg = s['tipe'] == 'pg';
                final tipe = isPg ? 'Pilihan Ganda' : 'Esai';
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
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: isPg
                                    ? Colors.blue.withValues(alpha: 0.1)
                                    : Colors.orange.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                isPg ? Icons.check_circle_outline : Icons.edit,
                                color: isPg ? Colors.blue : Colors.orange,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: scheme.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          tipe,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      Icon(
                                        Icons.timer_outlined,
                                        size: 14,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${s['durasi_detik']}s',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    s['pertanyaan'] ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Bobot Nilai: ${s['bobot']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              icon: const Icon(Icons.edit, size: 18),
                              label: const Text('Edit'),
                              onPressed: () =>
                                  _showAddSoalDialog(soalToEdit: s),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              icon: const Icon(
                                Icons.delete,
                                size: 18,
                                color: Colors.red,
                              ),
                              label: const Text(
                                'Hapus',
                                style: TextStyle(color: Colors.red),
                              ),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Hapus Soal?'),
                                    content: const Text(
                                      'Soal ini akan dihapus permanen.',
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
                                  await _service.deleteSoal(s['id']);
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
        onPressed: _showAddSoalDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddSoalDialog extends StatefulWidget {
  final String kuisId;
  final VoidCallback onSuccess;
  final String? initialTipe;
  final Map<String, dynamic>? soalToEdit;

  const AddSoalDialog({
    super.key,
    required this.kuisId,
    required this.onSuccess,
    this.initialTipe,
    this.soalToEdit,
  });

  @override
  State<AddSoalDialog> createState() => _AddSoalDialogState();
}

class _AddSoalDialogState extends State<AddSoalDialog> {
  final _pertanyaanController = TextEditingController();
  final _bobotController = TextEditingController(text: '10');
  final _timerController = TextEditingController(text: '60');

  late String _tipe;
  bool _isTipeLocked = false;

  // Untuk PG
  final List<TextEditingController> _jawabanControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  int _correctAnswerIndex = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.soalToEdit != null) {
      final s = widget.soalToEdit!;
      _pertanyaanController.text = s['pertanyaan'] ?? '';
      _bobotController.text = (s['bobot'] ?? 10).toString();
      _timerController.text = (s['durasi_detik'] ?? 60).toString();
      _tipe = s['tipe'] ?? 'pg';
      _isTipeLocked = true; // Lock type when editing to simplify logic

      if (_tipe == 'pg') {
        final answers = s['jawaban'] as List<dynamic>? ?? [];
        for (int i = 0; i < 4 && i < answers.length; i++) {
          final a = answers[i];
          _jawabanControllers[i].text = a['teks_jawaban'] ?? '';
          if (a['is_correct'] == true) {
            _correctAnswerIndex = i;
          }
        }
      }
    } else {
      if (widget.initialTipe == 'pg' || widget.initialTipe == 'esai') {
        _tipe = widget.initialTipe!;
        _isTipeLocked = true;
      } else {
        _tipe = 'pg'; // Default for campuran or null
        _isTipeLocked = false;
      }
    }
  }

  Future<void> _submit() async {
    if (_pertanyaanController.text.isEmpty) return;

    setState(() => _isLoading = true);
    final service = SupabaseService();

    try {
      List<Map<String, dynamic>>? jawabanList;
      if (_tipe == 'pg') {
        jawabanList = [];
        for (int i = 0; i < 4; i++) {
          if (_jawabanControllers[i].text.isNotEmpty) {
            jawabanList.add({
              'teks': _jawabanControllers[i].text,
              'is_correct': i == _correctAnswerIndex,
            });
          }
        }
        if (jawabanList.length < 2) {
          throw Exception('Minimal 2 pilihan jawaban untuk PG');
        }
      }

      if (widget.soalToEdit != null) {
        // UPDATE
        await service.updateSoal(
          id: widget.soalToEdit!['id'],
          pertanyaan: _pertanyaanController.text,
          tipe: _tipe,
          bobot: int.tryParse(_bobotController.text) ?? 10,
          durasiDetik: int.tryParse(_timerController.text) ?? 60,
          jawabanList: jawabanList,
        );
      } else {
        // INSERT
        await service.insertSoal(
          kuisId: widget.kuisId,
          pertanyaan: _pertanyaanController.text,
          tipe: _tipe,
          bobot: int.tryParse(_bobotController.text) ?? 10,
          durasiDetik: int.tryParse(_timerController.text) ?? 60,
          jawabanList: jawabanList,
        );
      }

      widget.onSuccess();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    InputDecoration inputDecor(String label) {
      return InputDecoration(
        labelText: label,
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary),
        ),
      );
    }

    return AlertDialog(
      title: Text(
        widget.soalToEdit != null
            ? 'Edit Soal'
            : 'Tambah Soal (${_tipe.toUpperCase()})',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      backgroundColor: scheme.surface,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            if (!_isTipeLocked) ...[
              DropdownButtonFormField<String>(
                initialValue: _tipe,
                decoration: inputDecor('Tipe Soal'),
                items: const [
                  DropdownMenuItem(value: 'pg', child: Text('Pilihan Ganda')),
                  DropdownMenuItem(value: 'esai', child: Text('Esai')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _tipe = val);
                },
              ),
              const SizedBox(height: 16),
            ],

            TextField(
              controller: _pertanyaanController,
              decoration: inputDecor('Pertanyaan'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _bobotController,
                    decoration: inputDecor('Bobot Nilai'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _timerController,
                    decoration: inputDecor('Timer (detik)'),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_tipe == 'pg') ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 8, left: 4),
                  child: Text(
                    'Pilihan Jawaban (Pilih radio untuk kunci):',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              for (int i = 0; i < 4; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Radio<int>(
                        value: i,
                        groupValue: _correctAnswerIndex,
                        activeColor: scheme.primary,
                        onChanged: (val) {
                          setState(() => _correctAnswerIndex = val!);
                        },
                      ),
                      Expanded(
                        child: TextField(
                          controller: _jawabanControllers[i],
                          decoration: inputDecor(
                            'Pilihan ${String.fromCharCode(65 + i)}',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: scheme.onPrimary,
                  ),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}
