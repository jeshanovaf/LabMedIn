import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'pengerjaan_kuis_page.dart';

class KuisTugasPage extends StatefulWidget {
  final String? initialKode;
  const KuisTugasPage({super.key, this.initialKode});

  @override
  State<KuisTugasPage> createState() => _KuisTugasPageState();
}

class _KuisTugasPageState extends State<KuisTugasPage> {
  late final TextEditingController _kodeController;
  final _service = SupabaseService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _kodeController = TextEditingController(text: widget.initialKode);
  }

  Future<void> _handleMasukKuis() async {
    final kode = _kodeController.text.trim();
    if (kode.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Mohon masukkan kode kuis')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final kuis = await _service.getKuisByKode(kode);
      if (kuis == null) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Kuis tidak ditemukan')));
        }
        return;
      }

      if (mounted) {
        // Clear controller
        _kodeController.clear();

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PengerjaanKuisPage(
              kuisId: kuis['id'].toString(),
              judulKuis: kuis['judul'] ?? 'Kuis',
              durasiTotalMenit:
                  (kuis['durasi_total_menit'] as num?)?.toInt() ?? 60,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(title: const Text('Kuis & Tugas'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Card Masuk Kuis
            Card(
              elevation: 0,
              color: scheme.secondaryContainer.withOpacity(0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: scheme.outlineVariant.withOpacity(0.5)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: scheme.surface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.quiz_rounded,
                            color: scheme.primary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Text(
                            'Masuk Kuis',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Masukkan kode unik kuis yang diberikan oleh dosen untuk mulai mengerjakan kuis.',
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _kodeController,
                      decoration: InputDecoration(
                        labelText: 'Kode Kuis',
                        hintText: 'Contoh: KUIS123',
                        filled: true,
                        fillColor: scheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: scheme.outlineVariant.withOpacity(0.5),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: scheme.primary,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.all(20),
                        prefixIcon: Icon(
                          Icons.vpn_key_rounded,
                          color: scheme.primary,
                        ),
                        helperText: 'Pastikan kode sesuai (huruf besar/kecil)',
                        helperStyle: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                      textCapitalization: TextCapitalization.characters,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleMasukKuis,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: scheme.primary,
                        foregroundColor: scheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: scheme.onPrimary,
                                strokeWidth: 3,
                              ),
                            )
                          : const Text(
                              'Masuk Kuis',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
