import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../../services/supabase_service.dart';

class AddTugasPage extends StatefulWidget {
  final String kelasId;
  final Map<String, dynamic>? tugasToEdit;

  const AddTugasPage({super.key, required this.kelasId, this.tugasToEdit});

  @override
  State<AddTugasPage> createState() => _AddTugasPageState();
}

class _AddTugasPageState extends State<AddTugasPage> {
  final _judulController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _linkController = TextEditingController();
  final _service = SupabaseService();

  String _tipe = 'teks'; // teks, file, link
  PlatformFile? _selectedFile;
  bool _isLoading = false;
  DateTime? _deadline;

  @override
  void initState() {
    super.initState();
    if (widget.tugasToEdit != null) {
      final t = widget.tugasToEdit!;
      _judulController.text = t['judul'] ?? '';
      _deskripsiController.text = t['deskripsi'] ?? '';
      _tipe = t['tipe'] ?? 'teks';
      if (_tipe == 'link') {
        _linkController.text = t['link_url'] ?? '';
      }
      if (t['deadline'] != null) {
        _deadline = DateTime.tryParse(t['deadline'])?.toLocal();
      }
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'pdf',
        'doc',
        'docx',
        'ppt',
        'pptx',
        'jpg',
        'png',
        'mp4',
        'zip',
        'rar',
      ],
    );
    if (result != null) {
      setState(() {
        _selectedFile = result.files.first;
      });
    }
  }

  Future<void> _submit() async {
    if (_judulController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Judul wajib diisi')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? fileUrl;
      String? linkUrl;

      if (_tipe == 'file' && _selectedFile != null) {
        if (_selectedFile!.bytes != null || _selectedFile!.path != null) {
          List<int> bytes;
          if (_selectedFile!.bytes != null) {
            bytes = _selectedFile!.bytes!;
          } else {
            // Fallback for mobile where bytes might be null but path exists
            bytes = await File(_selectedFile!.path!).readAsBytes();
          }

          final ext = _selectedFile!.extension ?? 'bin';
          final name = '${DateTime.now().millisecondsSinceEpoch}.$ext';
          final path = 'tugas/$name';

          fileUrl = await _service.uploadFile(
            'materi_files', // Reusing same bucket or create new 'tugas_files' if needed. Assuming reuse for simplicity as per "samakan materi"
            path,
            bytes,
            contentType: 'application/octet-stream',
          );
        }
      } else if (_tipe == 'link') {
        linkUrl = _linkController.text;
      }

      if (widget.tugasToEdit != null) {
        await _service.updateTugas(
          id: widget.tugasToEdit!['id'].toString(),
          judul: _judulController.text,
          deskripsi: _deskripsiController.text,
          tipe: _tipe,
          fileUrl: fileUrl,
          linkUrl: linkUrl,
          deadline: _deadline,
        );
      } else {
        await _service.insertTugas(
          judul: _judulController.text,
          deskripsi: _deskripsiController.text,
          kelasId: widget.kelasId,
          tipe: _tipe,
          fileUrl: fileUrl,
          linkUrl: linkUrl,
          deadline: _deadline,
        );
      }

      if (!mounted) return;
      Navigator.pop(context, true); // Return true to signal refresh
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tugasToEdit != null ? 'Edit Tugas' : 'Tambah Tugas'),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _judulController,
                decoration: InputDecoration(
                  labelText: 'Judul Tugas',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: scheme.primary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _deskripsiController,
                decoration: InputDecoration(
                  labelText: 'Deskripsi / Instruksi',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: scheme.primary),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final now = DateTime.now();
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: _deadline ?? now,
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 365)),
                  );
                  if (pickedDate != null) {
                    if (!mounted) return;
                    final pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(
                        _deadline ??
                            DateTime(now.year, now.month, now.day, 23, 59),
                      ),
                    );
                    if (pickedTime != null) {
                      setState(() {
                        _deadline = DateTime(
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
                  decoration: InputDecoration(
                    labelText: 'Deadline (Batas Waktu)',
                    border: const OutlineInputBorder(),
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _deadline != null
                        ? DateFormat(
                            'EEEE, d MMM yyyy HH:mm',
                            'id_ID',
                          ).format(_deadline!)
                        : 'Belum diatur',
                    style: TextStyle(
                      color: _deadline == null
                          ? scheme.onSurfaceVariant
                          : scheme.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _tipe,
                decoration: InputDecoration(
                  labelText: 'Tipe Lampiran',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: scheme.primary),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'teks', child: Text('Teks Saja')),
                  DropdownMenuItem(
                    value: 'file',
                    child: Text('Upload File (PDF/Doc/Zip)'),
                  ),
                  DropdownMenuItem(value: 'link', child: Text('Tautan / Link')),
                ],
                onChanged: (val) {
                  setState(() {
                    _tipe = val ?? 'teks';
                  });
                },
              ),
              const SizedBox(height: 16),

              if (_tipe == 'file') ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: scheme.outline),
                    borderRadius: BorderRadius.circular(8),
                    color: scheme.surface,
                  ),
                  child: Column(
                    children: [
                      if (_selectedFile != null)
                        Column(
                          children: [
                            Icon(
                              Icons.insert_drive_file,
                              size: 48,
                              color: scheme.primary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _selectedFile!.name,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _pickFile,
                              child: const Text('Ganti File'),
                            ),
                          ],
                        )
                      else
                        ElevatedButton.icon(
                          onPressed: _pickFile,
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Pilih File'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: scheme.surface,
                            foregroundColor: scheme.primary,
                            side: BorderSide(color: scheme.primary),
                            elevation: 0,
                          ),
                        ),
                    ],
                  ),
                ),
              ],

              if (_tipe == 'link') ...[
                TextField(
                  controller: _linkController,
                  decoration: InputDecoration(
                    labelText: 'URL Link',
                    border: const OutlineInputBorder(),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: scheme.primary),
                    ),
                    prefixIcon: const Icon(Icons.link),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.paste),
                      tooltip: 'Paste Link',
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final data = await Clipboard.getData(
                          Clipboard.kTextPlain,
                        );
                        if (data?.text != null) {
                          setState(() {
                            _linkController.text = data!.text!;
                          });
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Link ditempel!'),
                              duration: Duration(milliseconds: 500),
                            ),
                          );
                        } else {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Clipboard kosong atau bukan teks'),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                  ),
                  child: _isLoading
                      ? CircularProgressIndicator(color: scheme.onPrimary)
                      : const Text('Simpan Tugas'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
