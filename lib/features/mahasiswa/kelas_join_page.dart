import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';

class KelasJoinPage extends StatefulWidget {
  const KelasJoinPage({super.key});
  @override
  State<KelasJoinPage> createState() => _KelasJoinPageState();
}

class _KelasJoinPageState extends State<KelasJoinPage> {
  final _service = SupabaseService();
  final _kodeController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(title: const Text('Gabung Kelas'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                children: [
                  Icon(Icons.school_outlined, size: 64, color: scheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Masuk Kelas',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Masukkan kode kelas yang diberikan oleh dosen Anda untuk bergabung.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _kodeController,
                    decoration: InputDecoration(
                      labelText: 'Kode Kelas',
                      hintText: 'Contoh: 123456',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: scheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: scheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: scheme.primary),
                      ),
                      contentPadding: const EdgeInsets.all(16),
                      prefixIcon: const Icon(Icons.vpn_key_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        final kode = _kodeController.text.trim();
                        if (kode.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Kode kelas tidak boleh kosong'),
                            ),
                          );
                          return;
                        }
                        final messenger = ScaffoldMessenger.of(context);
                        final nav = Navigator.of(context);

                        try {
                          await _service.joinKelasByKode(kode);
                          if (!mounted) return;
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Berhasil gabung kelas'),
                            ),
                          );
                          nav.pop(); // Go back to refresh list
                        } catch (e) {
                          if (!mounted) return;
                          String msg = e.toString();
                          if (msg.contains('Kelas tidak ditemukan')) {
                            msg = 'Kode kelas tidak valid.';
                          } else if (msg.contains('duplicate key') ||
                              msg.contains('unique constraint')) {
                            msg = 'Anda sudah bergabung di kelas ini.';
                          }
                          messenger.showSnackBar(SnackBar(content: Text(msg)));
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: scheme.primary,
                        foregroundColor: scheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Gabung Sekarang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
