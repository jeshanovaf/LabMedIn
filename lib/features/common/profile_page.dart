import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'package:labmedin/features/auth/login_page.dart';
import 'package:labmedin/features/common/help_center_page.dart';
import 'package:labmedin/features/common/privacy_policy_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _service = SupabaseService();
  final _nameController = TextEditingController();

  Map<String, dynamic>? _profile;
  bool _isLoading = false;

  // Notification Settings (Mock state for UI)
  bool _notifTugas = true;
  bool _notifJadwal = true;
  bool _notifPengumuman = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final p = await _service.getMyProfile();
    if (mounted) {
      setState(() {
        _profile = p;
        _nameController.text = p?['full_name']?.toString() ?? '';
        _isLoading = false;
      });
    }
  }

  String _getAccountStatus(String? role) {
    if (role == 'admin') return 'Super Admin';
    if (role == 'dosen') return 'Dosen Terverifikasi';
    if (role == 'mahasiswa') return 'Mahasiswa Aktif';
    return 'Pengguna';
  }

  Future<void> _pickAndUploadImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null && result.files.single.bytes != null) {
      setState(() => _isLoading = true);
      try {
        final bytes = result.files.single.bytes!;
        final ext = result.files.single.extension ?? 'jpg';
        final userId = _service.currentUser?.id;

        if (userId == null) {
          throw Exception('User ID not found');
        }

        // Use a timestamp to avoid caching issues
        final path =
            '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';

        // Upload to 'avatars' bucket
        final url = await _service.uploadFile(
          'avatars',
          path,
          bytes,
          contentType: 'image/$ext',
        );

        // Update profile
        await _service.updateMyProfile(avatarUrl: url);

        // Reload
        await _load();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Foto profil berhasil diperbarui')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Gagal upload foto: $e')));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveName() async {
    if (_nameController.text.trim().isEmpty) return;

    // Unfocus first
    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);
    try {
      await _service.updateMyProfile(fullName: _nameController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Nama berhasil disimpan')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan nama: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final role = _profile?['role']?.toString();
    final avatarUrl = _profile?['avatar_url']?.toString();
    final status = _getAccountStatus(role);
    final email = _profile?['email']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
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
        child: _isLoading && _profile == null
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: scheme.primaryContainer,
                            backgroundImage:
                                avatarUrl != null && avatarUrl.isNotEmpty
                                ? NetworkImage(avatarUrl)
                                : null,
                            child: avatarUrl == null || avatarUrl.isEmpty
                                ? Icon(
                                    Icons.person,
                                    size: 50,
                                    color: scheme.onPrimaryContainer,
                                  )
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Material(
                              color: scheme.primary,
                              shape: const CircleBorder(),
                              child: InkWell(
                                onTap: _pickAndUploadImage,
                                customBorder: const CircleBorder(),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  child: Icon(
                                    Icons.camera_alt,
                                    size: 16,
                                    color: scheme.onPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: IntrinsicWidth(
                            child: TextField(
                              controller: _nameController,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Nama Lengkap',
                                border: InputBorder.none,
                                suffixIcon: Icon(Icons.edit, size: 16),
                              ),
                              onSubmitted: (_) => _saveName(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      status,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: scheme.primary,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      email,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Pengaturan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: const Text('Pengingat Tugas'),
                            value: _notifTugas,
                            activeThumbColor: scheme.primary,
                            onChanged: (val) =>
                                setState(() => _notifTugas = val),
                            secondary: Icon(
                              Icons.assignment_outlined,
                              color: scheme.primary,
                            ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            title: const Text('Jadwal Praktikum'),
                            value: _notifJadwal,
                            activeThumbColor: scheme.primary,
                            onChanged: (val) =>
                                setState(() => _notifJadwal = val),
                            secondary: Icon(
                              Icons.calendar_month_outlined,
                              color: scheme.primary,
                            ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            title: const Text('Pengumuman Dosen'),
                            value: _notifPengumuman,
                            activeThumbColor: scheme.primary,
                            onChanged: (val) =>
                                setState(() => _notifPengumuman = val),
                            secondary: Icon(
                              Icons.campaign_outlined,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Bantuan & Legalitas',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: Icon(
                              Icons.help_outline,
                              color: scheme.primary,
                            ),
                            title: const Text('Pusat Bantuan'),
                            subtitle: const Text('FAQ & Lapor Bug'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const HelpCenterPage(),
                                ),
                              );
                            },
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: Icon(
                              Icons.privacy_tip_outlined,
                              color: scheme.primary,
                            ),
                            title: const Text('Kebijakan Privasi'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PrivacyPolicyPage(),
                                ),
                              );
                            },
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: Icon(
                              Icons.info_outline,
                              color: scheme.primary,
                            ),
                            title: const Text('Versi Aplikasi'),
                            subtitle: const Text('1.0.0'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          await _service.logout();
                          if (mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginPage(),
                              ),
                              (route) => false,
                            );
                          }
                        },
                        child: const Text(
                          'Keluar Aplikasi',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
      ),
    );
  }
}
