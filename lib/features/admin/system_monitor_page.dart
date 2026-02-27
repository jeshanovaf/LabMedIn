import 'package:flutter/material.dart';
import 'dart:math';

class SystemMonitorPage extends StatefulWidget {
  const SystemMonitorPage({super.key});

  @override
  State<SystemMonitorPage> createState() => _SystemMonitorPageState();
}

class _SystemMonitorPageState extends State<SystemMonitorPage> {
  // Simulated metrics
  double _memoryUsage = 0.45; // 45%
  int _activeUsers = 12;
  bool _alert = false;
  final List<String> _logs = [];

  @override
  void initState() {
    super.initState();
    _simulateLiveUpdates();
    _generateLogs();
  }

  void _simulateLiveUpdates() {
    // Simulate changing metrics every few seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        final random = Random();
        _memoryUsage = 0.3 + (random.nextDouble() * 0.4); // 30-70%
        _activeUsers = 10 + random.nextInt(20);
        _alert = _memoryUsage > 0.65; // Alert if > 65%
      });
      _simulateLiveUpdates();
    });
  }

  void _generateLogs() {
    _logs.addAll([
      '[INFO] System started at ${DateTime.now().subtract(const Duration(hours: 2))}',
      '[INFO] Database connection established',
      '[INFO] Backup service ready',
      '[WARN] High latency detected on node-1',
      '[INFO] User authentication service active',
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Monitoring Sistem')),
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
            if (_alert)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  border: Border.all(color: scheme.error),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: scheme.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'PERINGATAN: Lonjakan trafik terdeteksi! Penggunaan memori tinggi.',
                        style: TextStyle(
                          color: scheme.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            _buildMetricCard(
              'Status Server',
              'Online',
              Icons.dns,
              scheme.secondary,
              subtitle: 'Uptime: 99.9%',
            ),
            const SizedBox(height: 12),
            _buildMetricCard(
              'Penggunaan Memori',
              '${(_memoryUsage * 100).toStringAsFixed(1)}%',
              Icons.memory,
              _memoryUsage > 0.6 ? scheme.tertiary : scheme.primary,
              progress: _memoryUsage,
            ),
            const SizedBox(height: 12),
            _buildMetricCard(
              'Active Sessions',
              '$_activeUsers',
              Icons.wifi_tethering,
              scheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Log Aktivitas (Live)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: scheme.inverseSurface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: scheme.outline.withValues(alpha: 0.25),
                ),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _logs.length,
                itemBuilder: (context, index) {
                  final log = _logs[_logs.length - 1 - index];
                  Color color = scheme.secondary;
                  if (log.contains('[WARN]')) color = scheme.tertiary;
                  if (log.contains('[ERROR]')) color = scheme.error;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      log,
                      style: TextStyle(
                        color: color,
                        fontFamily: 'Courier',
                        fontSize: 12,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color,
      {String? subtitle, double? progress}) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, size: 32, color: color),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: TextStyle(color: scheme.onSurfaceVariant)),
                      Text(
                        value,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: color),
                      ),
                      if (subtitle != null)
                        Text(subtitle, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            if (progress != null) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(value: progress, color: color),
            ]
          ],
        ),
      ),
    );
  }
}
