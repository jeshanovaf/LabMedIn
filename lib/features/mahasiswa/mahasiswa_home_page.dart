import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'package:labmedin/features/auth/login_page.dart';
import 'package:labmedin/features/mahasiswa/kalkulator_leukosit_page.dart';
import 'package:labmedin/features/mahasiswa/laboratorium_virtual_page.dart';
import 'package:labmedin/features/mahasiswa/kelas_saya_page.dart';
import 'package:labmedin/features/mahasiswa/area_praktikum_page.dart';
import 'package:labmedin/features/mahasiswa/catatan_digital_page.dart';
import 'package:labmedin/features/mahasiswa/reward_center_page.dart';
import 'package:labmedin/features/common/profile_page.dart';
import 'package:labmedin/features/common/notification_page.dart';
import 'package:labmedin/features/mahasiswa/materi_umum_list_page.dart';
import 'package:labmedin/features/mahasiswa/kuis_tugas_page.dart';
import 'package:labmedin/features/mahasiswa/buku_nilai_page.dart';
import 'package:intl/intl.dart';
import 'package:labmedin/features/mahasiswa/tugas_submission_page.dart';

class MahasiswaHomePage extends StatelessWidget {
  const MahasiswaHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = SupabaseService();
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Mahasiswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await service.logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _RoleHeaderCard(
              title: 'Selamat datang',
              subtitle: 'Pilih menu untuk mulai belajar dan berlatih',
              icon: Icons.school_rounded,
            ),
            const SizedBox(height: 18),
            // -- NOTIFICATION SECTION --
            FutureBuilder<List<Map<String, dynamic>>>(
              future: service.getStudentUpcomingDeadlines(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const SizedBox.shrink();
                }
                // Filter items that are really close (e.g. < 3 days)
                // If we want to show all future deadlines, we can remove the filter.
                // But user asked for "notification if approaching".
                final allItems = snapshot.data!;
                final items = allItems.where((item) {
                  final deadline = DateTime.parse(item['deadline']).toLocal();
                  final diff = deadline.difference(DateTime.now());
                  return diff.inHours <= 72; // 3 days
                }).toList();

                if (items.isEmpty) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.access_time_filled, color: scheme.error),
                        const SizedBox(width: 8),
                        Text(
                          'Tenggat Waktu Mendekati',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: scheme.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...items.map((item) {
                      final deadline = DateTime.parse(
                        item['deadline'],
                      ).toLocal();
                      final now = DateTime.now();
                      final diff = deadline.difference(now);

                      String timeStr;
                      if (diff.inHours < 24 && diff.inHours > 0) {
                        timeStr = '${diff.inHours} jam lagi';
                      } else if (diff.inHours <= 0) {
                        timeStr = 'Segera!';
                      } else {
                        timeStr = '${diff.inDays} hari lagi';
                      }

                      return Card(
                        color: scheme.errorContainer,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: scheme.error,
                            foregroundColor: scheme.onError,
                            child: Icon(
                              item['type'] == 'Kuis'
                                  ? Icons.quiz
                                  : Icons.assignment,
                            ),
                          ),
                          title: Text(
                            item['judul'],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: scheme.onErrorContainer,
                            ),
                          ),
                          subtitle: Text(
                            '${item['type']} • ${item['kelas_nama']}\n$timeStr (${DateFormat('d MMM HH:mm', 'id_ID').format(deadline)})',
                            style: TextStyle(color: scheme.onErrorContainer),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: () {
                            if (item['type'] == 'Tugas') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      TugasSubmissionPage(tugas: item),
                                ),
                              );
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const KuisTugasPage(),
                                ),
                              );
                            }
                          },
                        ),
                      );
                    }),
                    const SizedBox(height: 18),
                  ],
                );
              },
            ),
            // -- END NOTIFICATION SECTION --
            Text(
              'Menu Utama',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final count = w < 360 ? 2 : (w < 700 ? 2 : 3);
                // Adjusted aspect ratio to prevent overflow
                final aspect = w < 360 ? 1.0 : 1.1;
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: count,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: aspect,
                  children: [
                    _MenuTile(
                      icon: Icons.biotech,
                      label: 'Laboratorium Virtual',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LaboratoriumVirtualPage(),
                        ),
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.school,
                      label: 'Kelas Saya',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const KelasSayaPage(),
                        ),
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.quiz,
                      label: 'Kuis & Tugas',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const KuisTugasPage(),
                        ),
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.science,
                      label: 'Area Praktikum',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AreaPraktikumPage(),
                        ),
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.grade,
                      label: 'Buku Nilai',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BukuNilaiPage(),
                        ),
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.note_alt,
                      label: 'Buku Catatan',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CatatanDigitalPage(),
                        ),
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.emoji_events,
                      label: 'Reward Center',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RewardCenterPage(),
                        ),
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.library_books,
                      label: 'Materi Umum',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MateriUmumListPage(),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const KalkulatorLeukositPage()),
        ),
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
        child: const Icon(Icons.flash_on),
      ),
    );
  }
}

class _RoleHeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _RoleHeaderCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.secondary.withValues(alpha: 80 / 255),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: scheme.onSecondary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: scheme.onSurface.withValues(alpha: 160 / 255),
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

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 40 / 255),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 30, color: scheme.onSurface),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
