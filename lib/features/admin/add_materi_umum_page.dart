import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/supabase_service.dart';

class AddMateriUmumPage extends StatefulWidget {
  final Map<String, dynamic>? materiToEdit;

  const AddMateriUmumPage({super.key, this.materiToEdit});

  @override
  State<AddMateriUmumPage> createState() => _AddMateriUmumPageState();
}

class _AddMateriUmumPageState extends State<AddMateriUmumPage> {
  final _judulController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _linkController = TextEditingController();
  final _service = SupabaseService();

  String _tipe = 'teks';
  PlatformFile? _selectedFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.materiToEdit != null) {
      final m = widget.materiToEdit!;
      _judulController.text = m['judul'] ?? '';
      _deskripsiController.text = m['deskripsi'] ?? '';
      _tipe = m['tipe'] ?? 'teks';
      if (_tipe == 'link') {
        _linkController.text = m['link_url'] ?? '';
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
            bytes = await File(_selectedFile!.path!).readAsBytes();
          }

          final ext = _selectedFile!.extension ?? 'bin';
          final name = 'umum_${DateTime.now().millisecondsSinceEpoch}.$ext';
          final path = 'materi_umum/$name';

          fileUrl = await _service.uploadFile(
            'materi_files',
            path,
            bytes,
            contentType: 'application/octet-stream',
          );
        }
      } else if (_tipe == 'link') {
        linkUrl = _linkController.text;
      }

      if (widget.materiToEdit != null) {
        await _service.updateMateriUmum(
          id: widget.materiToEdit!['id'].toString(),
          judul: _judulController.text,
          deskripsi: _deskripsiController.text,
          tipe: _tipe,
          fileUrl: fileUrl,
          linkUrl: linkUrl,
        );
      } else {
        await _service.insertMateriUmum(
          judul: _judulController.text,
          deskripsi: _deskripsiController.text,
          tipe: _tipe,
          fileUrl: fileUrl,
          linkUrl: linkUrl,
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
  Widget build(BuildContext buildCtx) {
    final isEditing = widget.materiToEdit != null;
    final scheme = Theme.of(buildCtx).colorScheme;

    InputDecoration inputDecor(String hint) {
      return InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant.withOpacity(0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary),
        ),
      );
    }

    Widget buildLabel(String text) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 4),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: scheme.onSurface,
            fontSize: 14,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Materi Umum' : 'Tambah Materi Umum'),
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              buildLabel('Judul Materi'),
              TextField(
                controller: _judulController,
                decoration: inputDecor('Masukkan judul materi...'),
              ),
              const SizedBox(height: 24),

              buildLabel('Deskripsi'),
              TextField(
                controller: _deskripsiController,
                decoration: inputDecor('Tulis deskripsi singkat...'),
                maxLines: 4,
              ),
              const SizedBox(height: 24),

              buildLabel('Tipe Materi'),
              DropdownButtonFormField<String>(
                key: ValueKey(_tipe),
                initialValue: _tipe,
                decoration: inputDecor('Pilih tipe materi'),
                items: const [
                  DropdownMenuItem(value: 'teks', child: Text('Teks Saja')),
                  DropdownMenuItem(
                    value: 'file',
                    child: Text('Upload File (PDF/Doc/Video)'),
                  ),
                  DropdownMenuItem(value: 'link', child: Text('Tautan / Link')),
                ],
                onChanged: (val) {
                  setState(() {
                    _tipe = val ?? 'teks';
                  });
                },
              ),
              const SizedBox(height: 24),

              if (_tipe == 'file') ...[
                buildLabel('Upload File'),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: scheme.outlineVariant.withOpacity(0.5),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      if (isEditing &&
                          widget.materiToEdit!['file_url'] != null &&
                          _selectedFile == null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            'File saat ini: ${widget.materiToEdit!['file_url'].toString().split('/').last}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      if (_selectedFile != null)
                        Column(
                          children: [
                            Icon(
                              Icons.insert_drive_file,
                              size: 48,
                              color: scheme.primary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _selectedFile!.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextButton.icon(
                              onPressed: _pickFile,
                              icon: const Icon(Icons.change_circle),
                              label: const Text('Ganti File'),
                            ),
                          ],
                        )
                      else
                        Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.cloud_upload_outlined,
                                size: 48,
                                color: scheme.primary.withOpacity(0.5),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: _pickFile,
                                icon: const Icon(Icons.upload_file),
                                label: const Text('Pilih File'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: scheme.surface,
                                  foregroundColor: scheme.primary,
                                  side: BorderSide(color: scheme.primary),
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],

              if (_tipe == 'link') ...[
                buildLabel('URL / Tautan'),
                TextField(
                  controller: _linkController,
                  decoration: inputDecor('https://...').copyWith(
                    prefixIcon: const Icon(Icons.link),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.paste),
                      tooltip: 'Paste Link',
                      onPressed: () async {
                        final data = await Clipboard.getData(
                          Clipboard.kTextPlain,
                        );
                        if (!mounted) return;
                        if (data?.text != null) {
                          setState(() {
                            _linkController.text = data!.text!;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Link ditempel!'),
                              duration: Duration(milliseconds: 500),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 40),
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: scheme.onPrimary,
                          ),
                        )
                      : Text(
                          isEditing ? 'Simpan Perubahan' : 'Simpan Materi',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
