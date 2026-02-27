import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';
// // import 'modul_page.dart';
import 'catatan_digital_page.dart';
import 'reward_center_page.dart';
import 'kelas_saya_page.dart';
import 'laboratorium_virtual_page.dart';
import 'kuis_tugas_page.dart';

class MahasiswaDashboardPage extends StatefulWidget {
  const MahasiswaDashboardPage({super.key});

  @override
  State<MahasiswaDashboardPage> createState() => _MahasiswaDashboardPageState();
}

class _MahasiswaDashboardPageState extends State<MahasiswaDashboardPage> {
  final _service = SupabaseService();
  Map<String, dynamic> _gamificationStats = {};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = await _service.getUserGamificationStats();
    if (mounted) {
      setState(() {
        _gamificationStats = stats;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final level = _gamificationStats['level'] ?? 1;
    final xp = _gamificationStats['current_xp'] ?? 0;
    final score = _gamificationStats['total_score'] ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Mahasiswa')),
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
              // Gamification Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [scheme.primary, scheme.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level $level',
                      style: TextStyle(
                        color: scheme.onPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$xp XP | Total Score: $score',
                      style: TextStyle(
                        color: scheme.onPrimary.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: (xp % 1000) / 1000,
                      backgroundColor: scheme.onPrimary.withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation(scheme.onSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Next Level: 1000 XP',
                      style: TextStyle(
                        color: scheme.onPrimary.withValues(alpha: 0.6),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: [
                  _MenuCard(
                    icon: Icons.science,
                    title: 'Lab Virtual',
                    color: scheme.primary,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LaboratoriumVirtualPage(),
                        ),
                      );
                    },
                  ),
                  _MenuCard(
                    icon: Icons.class_,
                    title: 'Kelas Saya',
                    color: scheme.secondary,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const KelasSayaPage(),
                        ),
                      );
                    },
                  ),
                  _MenuCard(
                    icon: Icons.menu_book,
                    title: 'Modul Belajar',
                    color: scheme.primary,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Fitur Modul Belajar segera hadir!'),
                        ),
                      );
                    },
                  ),
                  _MenuCard(
                    icon: Icons.quiz,
                    title: 'Kuis & Tugas',
                    color: scheme.secondary,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const KuisTugasPage(),
                        ),
                      ).then((_) => _loadStats());
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.brown.withValues(alpha: 0.1),
                    child: const Icon(Icons.book, color: Colors.brown),
                  ),
                  title: const Text('Buku Catatan Digital'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CatatanDigitalPage(),
                      ),
                    );
                  },
                ),
              ),
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.amber.withValues(alpha: 0.1),
                    child: const Icon(Icons.emoji_events, color: Colors.amber),
                  ),
                  title: const Text('Reward Center'),
                  subtitle: const Text('Lihat pencapaianmu'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RewardCenterPage(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color color;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
