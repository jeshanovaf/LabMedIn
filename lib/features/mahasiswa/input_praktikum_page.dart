import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:labmedin/services/supabase_service.dart';

class InputPraktikumPage extends StatefulWidget {
  final Map<String, dynamic>? initialData;

  const InputPraktikumPage({super.key, this.initialData});

  @override
  State<InputPraktikumPage> createState() => _InputPraktikumPageState();
}

class _InputPraktikumPageState extends State<InputPraktikumPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = SupabaseService();

  // Header
  String? _selectedKelasId;
  final _judulController = TextEditingController();
  final _modulController = TextEditingController();
  String _status = 'draft';

  // Data Pengamatan
  final _kotak1Controller = TextEditingController(text: '0');
  final _kotak2Controller = TextEditingController(text: '0');
  final _kotak3Controller = TextEditingController(text: '0');
  final _kotak4Controller = TextEditingController(text: '0');
  int _totalSel = 0;

  // Perhitungan
  final _faktorController = TextEditingController(text: '0');
  final _volumeController = TextEditingController(text: '0');
  double _hasilAkhir = 0;

  // Dokumentasi
  String? _fotoName;
  Uint8List? _fotoBytes;
  String? _screenshotName;
  Uint8List? _screenshotBytes;

  // Catatan & Kesimpulan
  final _catatanController = TextEditingController();
  String? _kesimpulan; // 'Normal', 'Anemia', 'Polisitemia'

  bool _isLoading = false;
  List<Map<String, dynamic>> _kelasList = [];

  @override
  void initState() {
    super.initState();
    _loadKelas();
    _addListeners();
    if (widget.initialData != null) {
      _loadInitialData();
    }
  }

  void _loadInitialData() {
    final data = widget.initialData!;
    _selectedKelasId = data['kelas_id']?.toString();
    _judulController.text = data['judul'] ?? '';
    _modulController.text = data['modul'] ?? '';
    _status = data['status'] ?? 'draft';

    _kotak1Controller.text = (data['kotak_1'] ?? 0).toString();
    _kotak2Controller.text = (data['kotak_2'] ?? 0).toString();
    _kotak3Controller.text = (data['kotak_3'] ?? 0).toString();
    _kotak4Controller.text = (data['kotak_4'] ?? 0).toString();
    _totalSel = data['total_sel'] ?? 0;

    _faktorController.text = (data['faktor_pengenceran'] ?? 0).toString();
    _volumeController.text = (data['volume_kamar_hitung'] ?? 0).toString();
    _hasilAkhir = (data['hasil_akhir'] ?? 0).toDouble();

    _catatanController.text = data['catatan'] ?? '';
    _kesimpulan = data['kesimpulan'];

    if (data['foto_mikroskop_url'] != null) {
      _fotoName = 'File Tersimpan';
    }
    if (data['screenshot_simulator_url'] != null) {
      _screenshotName = 'File Tersimpan';
    }
  }

  void _loadKelas() async {
    try {
      final data = await _service.getKelasByMahasiswa();
      if (mounted) {
        setState(() {
          _kelasList = data;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat kelas: $e')));
      }
    }
  }

  void _addListeners() {
    void updateCounts() {
      final k1 = int.tryParse(_kotak1Controller.text) ?? 0;
      final k2 = int.tryParse(_kotak2Controller.text) ?? 0;
      final k3 = int.tryParse(_kotak3Controller.text) ?? 0;
      final k4 = int.tryParse(_kotak4Controller.text) ?? 0;
      setState(() {
        _totalSel = k1 + k2 + k3 + k4;
        updateHasil();
      });
    }

    _kotak1Controller.addListener(updateCounts);
    _kotak2Controller.addListener(updateCounts);
    _kotak3Controller.addListener(updateCounts);
    _kotak4Controller.addListener(updateCounts);

    void updateHasilListener() {
      setState(() {
        updateHasil();
      });
    }

    _faktorController.addListener(updateHasilListener);
    _volumeController.addListener(updateHasilListener);
  }

  void updateHasil() {
    final faktor = double.tryParse(_faktorController.text) ?? 0;
    final volume = double.tryParse(_volumeController.text) ?? 0;
    if (volume > 0) {
      _hasilAkhir = (_totalSel * faktor) / volume;
    } else {
      _hasilAkhir = 0;
    }
  }

  Future<void> _pickFile(bool isFoto) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        if (isFoto) {
          _fotoName = result.files.single.name;
          _fotoBytes = result.files.single.bytes;
        } else {
          _screenshotName = result.files.single.name;
          _screenshotBytes = result.files.single.bytes;
        }
      });
    }
  }

  Future<void> _submit(String newStatus) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedKelasId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih Kelas terlebih dahulu')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String? fotoUrl;
      String? screenshotUrl;

      if (_fotoBytes != null) {
        final path =
            'praktikum/${DateTime.now().millisecondsSinceEpoch}_foto_$_fotoName';
        fotoUrl = await _service.uploadFile(
          'materi_files',
          path,
          _fotoBytes!,
          contentType: 'image/jpeg',
        );
      }

      if (_screenshotBytes != null) {
        final path =
            'praktikum/${DateTime.now().millisecondsSinceEpoch}_ss_$_screenshotName';
        screenshotUrl = await _service.uploadFile(
          'materi_files',
          path,
          _screenshotBytes!,
          contentType: 'image/png',
        );
      }

      if (widget.initialData != null) {
        await _service.updateStudentPraktikumSubmission(
          id: widget.initialData!['id'],
          judul: _judulController.text,
          modul: _modulController.text,
          kotak1: int.tryParse(_kotak1Controller.text) ?? 0,
          kotak2: int.tryParse(_kotak2Controller.text) ?? 0,
          kotak3: int.tryParse(_kotak3Controller.text) ?? 0,
          kotak4: int.tryParse(_kotak4Controller.text) ?? 0,
          totalSel: _totalSel,
          faktorPengenceran: double.tryParse(_faktorController.text) ?? 0,
          volumeKamarHitung: double.tryParse(_volumeController.text) ?? 0,
          hasilAkhir: _hasilAkhir,
          fotoUrl: fotoUrl,
          screenshotUrl: screenshotUrl,
          catatan: _catatanController.text,
          kesimpulan: _kesimpulan,
          status: newStatus,
        );
      } else {
        await _service.createPraktikumSubmission(
          kelasId: _selectedKelasId!,
          judul: _judulController.text,
          modul: _modulController.text,
          kotak1: int.tryParse(_kotak1Controller.text) ?? 0,
          kotak2: int.tryParse(_kotak2Controller.text) ?? 0,
          kotak3: int.tryParse(_kotak3Controller.text) ?? 0,
          kotak4: int.tryParse(_kotak4Controller.text) ?? 0,
          totalSel: _totalSel,
          faktorPengenceran: double.tryParse(_faktorController.text) ?? 0,
          volumeKamarHitung: double.tryParse(_volumeController.text) ?? 0,
          hasilAkhir: _hasilAkhir,
          fotoUrl: fotoUrl,
          screenshotUrl: screenshotUrl,
          catatan: _catatanController.text,
          kesimpulan: _kesimpulan,
          status: newStatus,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newStatus == 'draft' ? 'Draft disimpan' : 'Laporan dikirim',
            ),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Laporan?'),
        content: const Text('Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      await _service.deletePraktikumSubmission(widget.initialData!['id']);
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Hasil Praktikum'),
        actions: [
          if (widget.initialData != null)
            IconButton(
              icon: Icon(Icons.delete, color: scheme.error),
              onPressed: _delete,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              height: double.infinity,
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Card
                      _buildSectionCard(
                        context,
                        title: 'Informasi Umum',
                        icon: Icons.info_outline,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue:
                                _kelasList.any(
                                  (k) =>
                                      k['kelas_id']?.toString() ==
                                      _selectedKelasId,
                                )
                                ? _selectedKelasId
                                : null,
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
                            items: _kelasList.map((k) {
                              final kelasObj =
                                  k['kelas'] as Map<String, dynamic>? ?? {};
                              final nama =
                                  kelasObj['nama']?.toString() ?? 'Kelas ?';
                              return DropdownMenuItem(
                                value: k['kelas_id']?.toString(),
                                child: Text(nama),
                              );
                            }).toList(),
                            onChanged: (v) =>
                                setState(() => _selectedKelasId = v),
                            validator: (v) =>
                                v == null ? 'Wajib dipilih' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _judulController,
                            decoration: InputDecoration(
                              labelText: 'Judul Praktikum',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Wajib diisi' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _modulController,
                            decoration: InputDecoration(
                              labelText: 'Modul',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Wajib diisi' : null,
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info,
                                  size: 16,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Status: $_status',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 1. Data Pengamatan
                      _buildSectionCard(
                        context,
                        title: 'Data Pengamatan (Input Angka)',
                        icon: Icons.grid_view,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildNumberInput(
                                  _kotak1Controller,
                                  'Kotak I (Kiri Atas)',
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildNumberInput(
                                  _kotak2Controller,
                                  'Kotak II (Kanan Atas)',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildNumberInput(
                                  _kotak3Controller,
                                  'Kotak III (Kiri Bawah)',
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildNumberInput(
                                  _kotak4Controller,
                                  'Kotak IV (Kanan Bawah)',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total Sel (Auto)',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: scheme.onSecondaryContainer,
                                  ),
                                ),
                                Text(
                                  '$_totalSel',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: scheme.onSecondaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 2. Perhitungan
                      _buildSectionCard(
                        context,
                        title: 'Perhitungan',
                        icon: Icons.calculate_outlined,
                        children: [
                          _buildNumberInput(
                            _faktorController,
                            'Faktor Pengenceran',
                          ),
                          const SizedBox(height: 16),
                          _buildNumberInput(
                            _volumeController,
                            'Volume Kamar Hitung',
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hasil Akhir (sel/mm³)',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: scheme.onPrimaryContainer,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _hasilAkhir.toStringAsFixed(2),
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: scheme.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 3. Unggah Dokumentasi
                      _buildSectionCard(
                        context,
                        title: 'Unggah Dokumentasi',
                        icon: Icons.upload_file,
                        children: [
                          _buildFilePicker(
                            context,
                            title: 'Foto Hasil Mikroskop',
                            fileName: _fotoName,
                            onPick: () => _pickFile(true),
                            icon: Icons.camera_alt,
                          ),
                          const SizedBox(height: 16),
                          _buildFilePicker(
                            context,
                            title: 'Screenshot Simulator',
                            fileName: _screenshotName,
                            onPick: () => _pickFile(false),
                            icon: Icons.image,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 4. Catatan & Kesimpulan
                      _buildSectionCard(
                        context,
                        title: 'Catatan & Kesimpulan',
                        icon: Icons.note_alt_outlined,
                        children: [
                          TextFormField(
                            controller: _catatanController,
                            decoration: InputDecoration(
                              labelText: 'Notes',
                              hintText: 'Tuliskan kendala atau observasi...',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            initialValue: _kesimpulan,
                            decoration: InputDecoration(
                              labelText: 'Kesimpulan',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: ['Normal', 'Anemia', 'Polisitemia']
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _kesimpulan = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // Footer Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _submit('draft'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Simpan Draft'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _submit('submitted'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                backgroundColor: scheme.primary,
                                foregroundColor: scheme.onPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Kirim Laporan'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildFilePicker(
    BuildContext context, {
    required String title,
    required String? fileName,
    required VoidCallback onPick,
    required IconData icon,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: scheme.onSurfaceVariant),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Text(
          fileName ?? 'Belum ada file',
          style: TextStyle(
            color: fileName != null ? scheme.primary : scheme.onSurfaceVariant,
            fontSize: 12,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: TextButton(onPressed: onPick, child: const Text('Pilih')),
      ),
    );
  }

  Widget _buildNumberInput(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}
