import 'package:flutter/material.dart';
import 'package:labmedin/features/admin/manage_user_page.dart';
import 'package:labmedin/features/admin/content_moderation_page.dart';
import 'package:labmedin/features/admin/learning_monitor_page.dart';
import 'package:labmedin/features/admin/system_monitor_page.dart';
import 'package:labmedin/features/admin/data_center_page.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Pusat Kendali Data (Manajemen CRUD)
              const _SectionHeader(
                title: '1. Pusat Kendali Data',
                subtitle: 'Manajemen CRUD & Validasi',
              ),
              const SizedBox(height: 12),
              _MenuTile(
                icon: Icons.people_alt_outlined,
                title: 'Manajemen Pengguna',
                subtitle: 'Validasi pendaftaran & blokir akses',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ManageUserPage()),
                ),
              ),
              _MenuTile(
                icon: Icons.verified_user_outlined,
                title: 'Kurasi Konten',
                subtitle: 'Tinjau & edit materi/kuis dosen',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ContentModerationPage(),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 2. Jendela Monitoring (Analitik Real-Time)
              const _SectionHeader(
                title: '2. Jendela Monitoring',
                subtitle: 'Analitik & Kesehatan Sistem',
              ),
              const SizedBox(height: 12),
              _MenuTile(
                icon: Icons.analytics_outlined,
                title: 'Monitoring Pembelajaran',
                subtitle: 'Grafik keaktifan & progres akademik',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LearningMonitorPage(),
                  ),
                ),
              ),
              _MenuTile(
                icon: Icons.monitor_heart_outlined,
                title: 'Monitoring Sistem',
                subtitle: 'Performa server & log aktivitas',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SystemMonitorPage()),
                ),
              ),

              const SizedBox(height: 24),

              // 3. Infrastruktur & Keamanan (Backend Utility)
              const _SectionHeader(
                title: '3. Infrastruktur & Keamanan',
                subtitle: 'Backup & Restore Data',
              ),
              const SizedBox(height: 12),
              _MenuTile(
                icon: Icons.security_outlined,
                title: 'Backup & Restore',
                subtitle: 'Amankan data ke Cloud/Lokal',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DataCenterPage()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
        ),
        const Divider(thickness: 1.5),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primary.withValues(alpha: 0.1),
          child: Icon(icon, color: scheme.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
