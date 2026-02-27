import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  final _searchController = TextEditingController();

  // FAQs Data
  final List<Map<String, String>> _faqs = [
    {
      'question': 'Mengapa hasil hitung sel saya selalu salah?',
      'answer':
          'Pastikan kamu sudah melakukan zoom (pinch) pada kotak yang benar dan melakukan tap tepat di tengah sel darah.',
    },
    {
      'question': 'Apakah materi bisa dibuka tanpa internet?',
      'answer':
          'Tentu! Klik ikon \'Download\' pada modul, dan kamu bisa membacanya kapan saja.',
    },
  ];

  // Category Detail Helper
  void _showCategoryDetail(
    BuildContext context,
    String title,
    String description,
    List<String> steps,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            final scheme = Theme.of(context).colorScheme;
            return Column(
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Title
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const Divider(),
                // Content
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Description
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: scheme.secondaryContainer),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: scheme.onSecondaryContainer,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                description,
                                style: TextStyle(
                                  color: scheme.onSecondaryContainer,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Langkah-langkah:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Steps
                      ...steps.asMap().entries.map((entry) {
                        final index = entry.key + 1;
                        final step = entry.value;
                        final splitStep = step.split(':');
                        final stepTitle = splitStep.isNotEmpty
                            ? splitStep[0].trim()
                            : '';
                        final stepContent = splitStep.length > 1
                            ? splitStep.sublist(1).join(':').trim()
                            : '';

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: scheme.primary,
                                child: Text(
                                  '$index',
                                  style: TextStyle(
                                    color: scheme.onPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (stepContent.isNotEmpty) ...[
                                      Text(
                                        stepTitle,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(stepContent),
                                    ] else
                                      Text(stepTitle),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _sendEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@labmedin.com',
      queryParameters: {
        'subject': 'Bantuan LabMedIn',
        'body': 'Halo Tim LabMedIn, saya mengalami kendala...',
      },
    );

    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tidak dapat membuka aplikasi email.'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pusat Bantuan'),
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // HEADER
          const Text(
            'Hai! Ada yang bisa Labby bantu hari ini?',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // SEARCH BAR
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Cari kendalamu di sini...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: scheme.outline),
              ),
              filled: true,
              fillColor: scheme.surfaceContainerHighest.withOpacity(0.3),
            ),
          ),
          const SizedBox(height: 24),

          // KATEGORI BANTUAN (GRID MENU)
          const Text(
            'Kategori Bantuan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.4,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              _HelpCategoryCard(
                icon: '🩺',
                title: 'Simulasi Lab',
                subtitle: 'Cara menggunakan alat',
                onTap: () => _showCategoryDetail(
                  context,
                  'Tata Cara Simulasi Lab',
                  'Gunakan menu ini jika kamu bingung cara mengoperasikan Hemometer digital.',
                  [
                    'Pilih Modul: Masuk ke menu "Laboratorium Virtual", Pilih "Simulasi Hemometer"',
                    'Siapkan Sampel: Ikuti animasi cara memindahkan sampel darah ke kamar hitung dengan cara drag and drop pipet.',
                    'Cari Fokus: Gunakan slider di sisi kanan layar untuk memperjelas gambar grid Improved Neubauer.',
                    'Navigasi Grid: Geser layar (swipe) untuk menemukan 5 kotak besar yang harus dihitung.',
                    'Mulai Menghitung: Ketuk (tap) pada sel darah yang terlihat. Gunakan fitur Loupe (Kaca Pembesar) agar tap lebih akurat.',
                    'Selesai: Klik tombol "Selesai Menghitung" agar hitunganmu keluar hasilnya.',
                  ],
                ),
              ),
              _HelpCategoryCard(
                icon: '🔑',
                title: 'Akun & Login',
                subtitle: 'Lupa password, profil',
                onTap: () => _showCategoryDetail(
                  context,
                  'Tata Cara Akun & Login',
                  'Gunakan menu ini untuk mengatur keamanan identitas digitalmu.',
                  [
                    'Ubah Profil: Masuk ke tab Profil, klik ikon pensil untuk mengganti nama atau klik ikon kamera foto profil kamu.',
                    'Lupa Password: Di halaman login awal, klik "Lupa Kata Sandi". Cek email untuk mendapatkan kode verifikasi (OTP).',
                  ],
                ),
              ),
              _HelpCategoryCard(
                icon: '📚',
                title: 'Materi & Kuis',
                subtitle: 'Masalah unduhan/skor',
                onTap: () => _showCategoryDetail(
                  context,
                  'Tata Cara Materi & Kuis',
                  'Gunakan menu ini agar proses belajarmu lebih lancar.',
                  [
                    'Akses Materi: Klik menu "Modul Belajar", pilih materi yang ingin dibaca.',
                    'Mengerjakan Kuis: Pastikan sinyal stabil sebelum klik "Masuk Kuis". Jangan keluar dari aplikasi selama pengerjaan agar progres tidak hilang.',
                    'Cek Nilai: Setelah selesai, nilai akan langsung muncul.',
                  ],
                ),
              ),
              _HelpCategoryCard(
                icon: '⚙️',
                title: 'Teknis App',
                subtitle: 'Lambat/Crash',
                onTap: () => _showCategoryDetail(
                  context,
                  'Tata Cara Kendala Teknis App',
                  'Gunakan menu ini jika aplikasi terasa tidak sehat.',
                  [
                    'Bersihkan Cache: Jika aplikasi terasa berat, masuk ke Pengaturan HP > Aplikasi > LabMedIn > Hapus Cache.',
                    'Update Aplikasi: Cek secara berkala. Fitur simulasi terbaru hanya berjalan di versi paling update.',
                    'Lapor Bug: Jika layar membeku (freeze), ambil Screenshot. Klik "Kirim Email Bantuan", dan lampirkan foto tersebut beserta penjelasan singkat.',
                    'Koneksi: Jika video tidak berputar, pastikan koneksi internetmu mencapai minimal 3 Mbps atau gunakan fitur download.',
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // FAQ
          const Text(
            'Pertanyaan Populer (FAQ)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ..._faqs.map(
            (faq) =>
                _FaqTile(question: faq['question']!, answer: faq['answer']!),
          ),

          const SizedBox(height: 32),

          // FOOTER
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withOpacity(0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text(
                  'Masalah belum selesai? Kirim Bantuan kepada tim kami:',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _sendEmail,
                  icon: const Icon(Icons.email_outlined),
                  label: const Text('Kirim Email Bantuan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _HelpCategoryCard extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HelpCategoryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(icon, style: const TextStyle(fontSize: 24)),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        title: Text(
          'Q: $question',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(
            'A: $answer',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
