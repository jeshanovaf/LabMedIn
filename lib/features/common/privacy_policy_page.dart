import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kebijakan Privasi'),
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            const Text(
              'Privasi Kamu adalah Prioritas LabMedIn',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Kami menjaga datamu seaman kami menjaga sampel di laboratorium.',
              style: TextStyle(
                fontSize: 16,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),

            // ISI KEBIJAKAN (ACCORDION)
            const _PolicyItem(
              icon: '🛡️',
              title: 'Data Apa yang Kami Ambil?',
              content:
                  'Kami hanya mencatat nama, email, dan NIM kamu untuk kebutuhan akademik. Kami juga merekam skor praktikummu agar Dosen bisa memberikan nilai terbaik.',
            ),
            const _PolicyItem(
              icon: '🧪',
              title: 'Bagaimana Kami Menggunakan Datamu?',
              content:
                  'Datamu digunakan untuk memantau progres belajarmu di aplikasi ini. Kami tidak akan pernah menjual atau membagikan datamu ke pihak luar selain kampusmu.',
            ),
            const _PolicyItem(
              icon: '🔒',
              title: 'Keamanan Data',
              content:
                  'Semua data dienkripsi dengan standar tinggi. Admin kami melakukan backup berkala untuk memastikan catatan praktikummu tidak akan hilang.',
            ),
            const _PolicyItem(
              icon: '📱',
              title: 'Hak Kamu sebagai Pengguna',
              content:
                  'Kamu berhak mengubah profilmu kapan saja atau meminta penghapusan akun jika sudah tidak digunakan lagi melalui Admin.',
            ),
            const SizedBox(height: 32),

            // KALIMAT PENUTUP
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    'Dengan menggunakan LabMedIn, kamu setuju untuk tumbuh dan belajar bersama kami secara aman. Yuk, lanjut praktikum lagi!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: scheme.primary,
                        foregroundColor: scheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Saya Mengerti',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _PolicyItem extends StatelessWidget {
  final String icon;
  final String title;
  final String content;

  const _PolicyItem({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: ExpansionTile(
        leading: Text(icon, style: const TextStyle(fontSize: 24)),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(
            content,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
