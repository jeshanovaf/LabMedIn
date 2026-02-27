import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'package:labmedin/features/auth/login_page.dart';
import 'package:labmedin/features/admin/manage_user_page.dart';
import 'package:labmedin/features/admin/content_moderation_page.dart';
import 'package:labmedin/features/admin/learning_monitor_page.dart';
import 'package:labmedin/features/admin/system_monitor_page.dart';
import 'package:labmedin/features/admin/data_center_page.dart';
import 'package:labmedin/features/common/profile_page.dart';
import 'package:labmedin/features/common/notification_page.dart';
import 'package:labmedin/features/admin/materi_umum_admin_page.dart';

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = SupabaseService();
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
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
            const _DashboardCounts(),
            const SizedBox(height: 18),
            _SectionTitle('Menu Utama'),
            const SizedBox(height: 12),
            _MenuGrid(
              items: [
                _MenuItem(
                  icon: Icons.people_alt,
                  label: 'Manajemen Pengguna',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ManageUserPage()),
                  ),
                ),
                _MenuItem(
                  icon: Icons.verified,
                  label: 'Manajemen Konten',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ContentModerationPage(),
                    ),
                  ),
                ),
                _MenuItem(
                  icon: Icons.show_chart,
                  label: 'Monitoring Pembelajaran',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LearningMonitorPage(),
                    ),
                  ),
                ),
                _MenuItem(
                  icon: Icons.monitor_heart,
                  label: 'Monitoring Sistem',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SystemMonitorPage(),
                    ),
                  ),
                ),
                _MenuItem(
                  icon: Icons.storage,
                  label: 'Pusat Data',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DataCenterPage()),
                  ),
                ),
                _MenuItem(
                  icon: Icons.library_books,
                  label: 'Materi Umum (Admin)',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MateriUmumAdminPage(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  const _StatCard({required this.title, required this.value});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: scheme.onSurface.withValues(alpha: 170 / 255),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  _MenuItem({required this.icon, required this.label, required this.onTap});
}

class _MenuGrid extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuGrid({required this.items});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width < 700 ? 2 : 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: MediaQuery.of(context).size.width < 360 ? 1.15 : 1.35,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 40 / 255),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(item.icon, size: 30, color: scheme.onSurface),
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: Text(
                      item.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DashboardCounts extends StatefulWidget {
  const _DashboardCounts();
  @override
  State<_DashboardCounts> createState() => _DashboardCountsState();
}

class _DashboardCountsState extends State<_DashboardCounts> {
  final _service = SupabaseService();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: _service.streamProfiles(),
          initialData: const [],
          builder: (context, snap) {
            if (snap.hasError) {
              return Row(
                children: const [
                  Expanded(
                    child: _StatCard(title: 'Mahasiswa Aktif', value: '0'),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(title: 'Total Dosen', value: '0'),
                  ),
                ],
              );
            }
            final list = snap.data ?? const [];
            final mCount = list
                .where((e) => e['role'] == 'mahasiswa')
                .length
                .toString();
            final dCount = list
                .where((e) => e['role'] == 'dosen')
                .length
                .toString();
            return Row(
              children: [
                Expanded(
                  child: _StatCard(title: 'Mahasiswa Aktif', value: mCount),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(title: 'Total Dosen', value: dCount),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: _service.streamKelas(),
          initialData: const [],
          builder: (context, snap) {
            if (snap.hasError) {
              return Row(
                children: const [
                  Expanded(
                    child: _StatCard(title: 'Kelas Berjalan', value: '0'),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(title: 'Status Server', value: 'Online'),
                  ),
                ],
              );
            }
            final kCount = (snap.data ?? const []).length.toString();
            return Row(
              children: [
                Expanded(
                  child: _StatCard(title: 'Kelas Berjalan', value: kCount),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: _StatCard(title: 'Status Server', value: 'Online'),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
