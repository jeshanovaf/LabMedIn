import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MateriDetailPage extends StatelessWidget {
  final Map<String, dynamic> materi;

  const MateriDetailPage({super.key, required this.materi});

  Future<void> _openUrl(BuildContext context, String urlString) async {
    try {
      final uri = Uri.parse(urlString);
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak bisa membuka tautan')),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak bisa membuka tautan')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final judul = materi['judul']?.toString() ?? 'Materi';
    final deskripsi = materi['deskripsi']?.toString() ?? '';
    final tipe = materi['tipe']?.toString() ?? 'teks';
    final linkUrl = materi['link_url']?.toString();
    final fileUrl = materi['file_url']?.toString();

    IconData iconData = _getIconForType(tipe);
    String typeLabel = _getLabelForType(tipe);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        title: const Text('Detail Materi'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: scheme.shadow.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      iconData,
                      size: 48,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    judul,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: scheme.outlineVariant.withValues(alpha: 0.5)),
                    ),
                    child: Text(
                      typeLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Description Section
            Text(
              'Deskripsi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                deskripsi.isNotEmpty
                    ? deskripsi
                    : 'Tidak ada deskripsi tambahan.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  color: scheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Actions
            if (tipe == 'link' && linkUrl != null && linkUrl.isNotEmpty)
              _buildActionButton(
                context,
                scheme,
                icon: Icons.open_in_new,
                label: 'Buka Tautan Materi',
                onTap: () => _openUrl(context, linkUrl),
              ),

            if (tipe == 'file' && fileUrl != null && fileUrl.isNotEmpty)
              _buildActionButton(
                context,
                scheme,
                icon: Icons.download_rounded,
                label: 'Unduh / Buka File',
                onTap: () => _openUrl(context, fileUrl),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    ColorScheme scheme, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  IconData _getIconForType(String tipe) {
    switch (tipe) {
      case 'file':
        return Icons.description_rounded;
      case 'link':
        return Icons.link_rounded;
      case 'video':
        return Icons.video_library_rounded;
      default:
        return Icons.article_rounded;
    }
  }

  String _getLabelForType(String tipe) {
    switch (tipe) {
      case 'file':
        return 'Dokumen / File';
      case 'link':
        return 'Tautan Web';
      case 'video':
        return 'Video Pembelajaran';
      default:
        return 'Teks / Artikel';
    }
  }
}
