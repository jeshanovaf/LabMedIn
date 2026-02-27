import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';

class LearningMonitorPage extends StatefulWidget {
  const LearningMonitorPage({super.key});

  @override
  State<LearningMonitorPage> createState() => _LearningMonitorPageState();
}

class _LearningMonitorPageState extends State<LearningMonitorPage> {
  final SupabaseService _service = SupabaseService();
  Map<String, int> _counts = {'mahasiswa': 0, 'dosen': 0, 'kelas': 0};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await _service.getDashboardCounts();
      if (mounted) {
        setState(() {
          _counts = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Monitoring Pembelajaran')),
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
                    Text(
                      'Statistik Akademik',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Mahasiswa',
                            _counts['mahasiswa'].toString(),
                            scheme.primary,
                            Icons.people,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            'Dosen',
                            _counts['dosen'].toString(),
                            scheme.tertiary,
                            Icons.school,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildStatCard(
                      'Kelas Aktif',
                      _counts['kelas'].toString(),
                      scheme.secondary,
                      Icons.class_,
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Grafik Keaktifan (Mingguan)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSimpleBarChart(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildStatCard(
      String title, String count, Color color, IconData icon) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(
              count,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleBarChart() {
    final scheme = Theme.of(context).colorScheme;
    // Simulated data
    final data = [
      {'day': 'Sen', 'value': 0.4},
      {'day': 'Sel', 'value': 0.7},
      {'day': 'Rab', 'value': 0.5},
      {'day': 'Kam', 'value': 0.8},
      {'day': 'Jum', 'value': 0.6},
      {'day': 'Sab', 'value': 0.3},
      {'day': 'Min', 'value': 0.2},
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: data.map((d) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 20,
                  height: 150 * (d['value'] as double),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  d['day'] as String,
                  style: TextStyle(color: scheme.onSurface),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
