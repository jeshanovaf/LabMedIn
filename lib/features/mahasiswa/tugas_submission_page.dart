import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'package:url_launcher/url_launcher.dart';

class TugasSubmissionPage extends StatefulWidget {
  final Map<String, dynamic> tugas;
  const TugasSubmissionPage({super.key, required this.tugas});

  @override
  State<TugasSubmissionPage> createState() => _TugasSubmissionPageState();
}

class _TugasSubmissionPageState extends State<TugasSubmissionPage> {
  final _service = SupabaseService();
  final _linkController = TextEditingController();
  final _catatanController = TextEditingController();

  Map<String, dynamic>? _submission;
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isEditing = false;

  // Form state
  String _submissionType = 'file'; // file, link
  PlatformFile? _selectedFile;

  @override
  void initState() {
    super.initState();
    _fetchSubmission();
  }

  Future<void> _fetchSubmission() async {
    setState(() => _isLoading = true);
    try {
      final sub = await _service.getMySubmissionForTugas(
        widget.tugas['id'].toString(),
      );
      if (mounted) {
        setState(() {
          _submission = sub;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading submission: $e')));
      }
    }
  }

  void _startEditing() {
    if (_submission == null) return;
    setState(() {
      _isEditing = true;
      _catatanController.text = _submission!['catatan']?.toString() ?? '';
      if (_submission!['link_url'] != null) {
        _submissionType = 'link';
        _linkController.text = _submission!['link_url'];
      } else {
        _submissionType = 'file';
        // We don't pre-fill _selectedFile because we can't create PlatformFile from URL easily.
        // We will handle "keep existing file" logic in _submit or UI.
      }
    });
  }

  Future<void> _deleteSubmission() async {
    if (_submission == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Jawaban?'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus jawaban ini? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSubmitting = true);
    try {
      await _service.deleteTugasSubmission(_submission!['id']);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jawaban berhasil dihapus')),
        );
        setState(() {
          _submission = null;
          _isEditing = false;
          _selectedFile = null;
          _linkController.clear();
          _catatanController.clear();
          _submissionType = 'file';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
    setState(() => _isSubmitting = true);
    try {
      String? fileUrl;
      String? linkUrl;

      if (_submissionType == 'file') {
        if (_selectedFile != null) {
          // New file selected
          List<int> bytes;
          if (_selectedFile!.bytes != null) {
            bytes = _selectedFile!.bytes!;
          } else if (_selectedFile!.path != null) {
            bytes = await File(_selectedFile!.path!).readAsBytes();
          } else {
            throw Exception('File error');
          }

          final ext = _selectedFile!.extension ?? 'bin';
          final name = '${DateTime.now().millisecondsSinceEpoch}.$ext';
          final path = 'tugas_submissions/$name';

          fileUrl = await _service.uploadFile(
            'materi_files',
            path,
            bytes,
            contentType: 'application/octet-stream',
          );
        } else if (_isEditing && _submission!['file_url'] != null) {
          // Keep existing file
          fileUrl = _submission!['file_url'];
        } else {
          throw Exception('File wajib dipilih');
        }
      } else if (_submissionType == 'link') {
        if (_linkController.text.isEmpty) {
          throw Exception('Link wajib diisi');
        }
        linkUrl = _linkController.text;
      }

      await _service.insertTugasSubmission(
        tugasId: widget.tugas['id'].toString(),
        fileUrl: fileUrl,
        linkUrl: linkUrl,
        catatan: _catatanController.text,
      );

      await _fetchSubmission();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Berhasil dikumpulkan!')));
        setState(() {
          _isEditing = false;
          _selectedFile = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showTaskDetails() {
    final t = widget.tugas;
    final tipeTugas = t['tipe'] ?? 'teks';
    final scheme = Theme.of(context).colorScheme;

    final deadlineStr = t['deadline'] as String?;
    DateTime? deadline;
    if (deadlineStr != null) {
      deadline = DateTime.tryParse(deadlineStr)?.toLocal();
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t['judul']?.toString() ?? 'Tugas'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (deadline != null) ...[
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 16, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Deadline: ${DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(deadline)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              Text(t['deskripsi']?.toString() ?? '-'),
              const SizedBox(height: 16),
              if (tipeTugas != 'teks')
                OutlinedButton.icon(
                  onPressed: () async {
                    final url = tipeTugas == 'file'
                        ? t['file_url']
                        : t['link_url'];
                    if (url != null) {
                      await launchUrl(
                        Uri.parse(url),
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
                  icon: Icon(
                    tipeTugas == 'file' ? Icons.attach_file : Icons.link,
                    color: scheme.primary,
                  ),
                  label: Text(
                    tipeTugas == 'file' ? 'Unduh Lampiran' : 'Buka Link',
                    style: TextStyle(color: scheme.primary),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext ctx) {
    final t = widget.tugas;
    final tipeTugas = t['tipe'] ?? 'teks';
    final scheme = Theme.of(context).colorScheme;

    final deadlineStr = t['deadline'] as String?;
    DateTime? deadline;
    if (deadlineStr != null) {
      deadline = DateTime.tryParse(deadlineStr)?.toLocal();
    }
    final isOverdue = deadline != null && DateTime.now().isAfter(deadline);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengumpulan Tugas')),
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
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- TUGAS DETAILS ---
                    Card(
                      elevation: 2,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _showTaskDetails,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      t['judul']?.toString() ?? 'Tugas',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.info_outline,
                                    color: scheme.primary,
                                    size: 20,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (deadline != null) ...[
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      size: 14,
                                      color: isOverdue
                                          ? Colors.red
                                          : scheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Deadline: ${DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(deadline)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: isOverdue
                                            ? Colors.red
                                            : scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                              ],
                              Text(
                                t['deskripsi']?.toString() ?? '-',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Klik untuk melihat detail',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: scheme.primary,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- SUBMISSION AREA ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isEditing ? 'Edit Jawaban' : 'Jawaban Anda',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_isEditing)
                          TextButton(
                            onPressed: () => setState(() {
                              _isEditing = false;
                              _selectedFile = null;
                            }),
                            child: const Text('Batal'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    if (_submission != null && !_isEditing) ...[
                      // ALREADY SUBMITTED (READ ONLY)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: scheme.secondary.withValues(alpha: 0.1),
                          border: Border.all(color: scheme.secondary),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: scheme.secondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Sudah Dikumpulkan',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: scheme.secondary,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(),
                            if (_submission!['file_url'] != null)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.file_present,
                                  color: scheme.primary,
                                ),
                                title: const Text('File Jawaban'),
                                trailing: const Icon(Icons.open_in_new),
                                onTap: () => launchUrl(
                                  Uri.parse(_submission!['file_url']),
                                  mode: LaunchMode.externalApplication,
                                ),
                              ),
                            if (_submission!['link_url'] != null)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.link,
                                  color: scheme.primary,
                                ),
                                title: Text(_submission!['link_url']),
                                trailing: const Icon(Icons.open_in_new),
                                onTap: () => launchUrl(
                                  Uri.parse(_submission!['link_url']),
                                  mode: LaunchMode.externalApplication,
                                ),
                              ),
                            if (_submission!['catatan'] != null &&
                                _submission!['catatan']
                                    .toString()
                                    .isNotEmpty) ...[
                              const SizedBox(height: 8),
                              const Text(
                                'Catatan:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(_submission!['catatan']),
                            ],
                            const SizedBox(height: 16),
                            // GRADING INFO
                            if (_submission!['nilai'] != null) ...[
                              const Divider(),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Nilai:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    _submission!['nilai'].toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ],
                              ),
                              if (_submission!['feedback'] != null &&
                                  _submission!['feedback']
                                      .toString()
                                      .isNotEmpty) ...[
                                const SizedBox(height: 8),
                                const Text(
                                  'Feedback:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: scheme.surface,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: scheme.outlineVariant,
                                    ),
                                  ),
                                  child: Text(
                                    _submission!['feedback'].toString(),
                                  ),
                                ),
                              ],
                            ] else ...[
                              // Buttons for Edit/Delete if not graded
                              const Divider(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: _deleteSubmission,
                                    icon: const Icon(Icons.delete),
                                    label: const Text('Hapus'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    onPressed: _startEditing,
                                    icon: const Icon(Icons.edit),
                                    label: const Text('Edit'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: scheme.primary,
                                      foregroundColor: scheme.onPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ] else ...[
                      // SUBMISSION FORM
                      if (_isEditing)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.orange),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.info, color: Colors.orange, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Anda sedang mengedit jawaban. Silakan ubah file/link atau catatan, lalu klik Update.',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: scheme.outlineVariant),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => setState(
                                        () => _submissionType = 'file',
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                          horizontal: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _submissionType == 'file'
                                              ? scheme.primaryContainer
                                              : null,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              _submissionType == 'file'
                                                  ? Icons.radio_button_checked
                                                  : Icons
                                                        .radio_button_unchecked,
                                              color: _submissionType == 'file'
                                                  ? scheme.primary
                                                  : scheme.onSurfaceVariant,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'Upload File',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w500,
                                                color: _submissionType == 'file'
                                                    ? scheme.onPrimaryContainer
                                                    : scheme.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => setState(
                                        () => _submissionType = 'link',
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                          horizontal: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _submissionType == 'link'
                                              ? scheme.primaryContainer
                                              : null,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              _submissionType == 'link'
                                                  ? Icons.radio_button_checked
                                                  : Icons
                                                        .radio_button_unchecked,
                                              color: _submissionType == 'link'
                                                  ? scheme.primary
                                                  : scheme.onSurfaceVariant,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'Kirim Link',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w500,
                                                color: _submissionType == 'link'
                                                    ? scheme.onPrimaryContainer
                                                    : scheme.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              if (_submissionType == 'file')
                                InkWell(
                                  onTap: _pickFile,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: scheme.outline,
                                        style: BorderStyle.solid,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      color: scheme.surfaceContainerLowest,
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.cloud_upload_outlined,
                                          size: 48,
                                          color: scheme.primary,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          _selectedFile != null
                                              ? _selectedFile!.name
                                              : (_isEditing &&
                                                    _submission?['file_url'] !=
                                                        null)
                                              ? 'File saat ini: Tersimpan (Klik untuk ganti)'
                                              : 'Klik untuk memilih file',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color:
                                                (_selectedFile != null ||
                                                    (_isEditing &&
                                                        _submission?['file_url'] !=
                                                            null))
                                                ? scheme.onSurface
                                                : scheme.onSurfaceVariant,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        if (_selectedFile == null &&
                                            !(_isEditing &&
                                                _submission?['file_url'] !=
                                                    null))
                                          Text(
                                            'PDF, DOC, JPG, PNG, ZIP (Max 10MB)',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                TextField(
                                  controller: _linkController,
                                  decoration: InputDecoration(
                                    labelText: 'URL Link',
                                    hintText: 'https://...',
                                    filled: true,
                                    fillColor: scheme.surfaceContainerLowest,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: scheme.outlineVariant,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: scheme.primary,
                                        width: 2,
                                      ),
                                    ),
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
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('Link ditempel!'),
                                              duration: Duration(
                                                milliseconds: 500,
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _catatanController,
                                decoration: const InputDecoration(
                                  labelText: 'Catatan (Opsional)',
                                  border: OutlineInputBorder(),
                                ),
                                maxLines: 3,
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _isSubmitting ? null : _submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: scheme.primary,
                                    foregroundColor: scheme.onPrimary,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                  ),
                                  child: _isSubmitting
                                      ? SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            color: scheme.onPrimary,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(
                                          _isEditing
                                              ? 'Update Jawaban'
                                              : 'Kumpulkan Tugas',
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
