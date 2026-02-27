import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';

class ManageUserPage extends StatefulWidget {
  const ManageUserPage({super.key});

  @override
  State<ManageUserPage> createState() => _ManageUserPageState();
}

class _ManageUserPageState extends State<ManageUserPage> {
  final _service = SupabaseService();
  String _filter = 'all'; // all, pending, active, blocked

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Pengguna'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FilterChip(
                  label: 'Semua',
                  selected: _filter == 'all',
                  onSelected: () => setState(() => _filter = 'all'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Perlu Approval',
                  selected: _filter == 'pending',
                  onSelected: () => setState(() => _filter = 'pending'),
                  color: scheme.tertiary,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Aktif',
                  selected: _filter == 'active',
                  onSelected: () => setState(() => _filter = 'active'),
                  color: scheme.secondary,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Diblokir',
                  selected: _filter == 'blocked',
                  onSelected: () => setState(() => _filter = 'blocked'),
                  color: scheme.error,
                ),
              ],
            ),
          ),
        ),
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
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: _service.streamProfiles(),
          initialData: const [],
          builder: (context, snap) {
            if (snap.hasError) {
              return const Center(child: Text('Gagal memuat pengguna'));
            }
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            var users = snap.data ?? [];

            if (_filter != 'all') {
              users = users.where((u) {
                final status =
                    u['status']?.toString() ?? 'active';
                return status == _filter;
              }).toList();
            }

            if (users.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 64,
                      color: scheme.outline.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tidak ada pengguna ${_filter != "all" ? _filter : ""}',
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: users.length,
              padding: const EdgeInsets.all(8),
              itemBuilder: (context, i) {
                final u = users[i];
                final id = u['id']?.toString() ?? '';
                final email = u['email']?.toString() ?? '(tanpa email)';
                final role = u['role']?.toString() ?? 'mahasiswa';
                final status = u['status']?.toString() ?? 'active';

                Color statusColor = scheme.secondary;
                if (status == 'pending') statusColor = scheme.tertiary;
                if (status == 'blocked') statusColor = scheme.error;

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: scheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      backgroundColor: statusColor.withValues(alpha: 0.1),
                      child: Icon(
                        status == 'blocked' ? Icons.block : Icons.person,
                        color: statusColor,
                      ),
                    ),
                    title: Text(
                      email,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.badge,
                              size: 14,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Role: ${role.toUpperCase()}',
                              style: TextStyle(color: scheme.onSurface),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            status.toUpperCase(),
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        final messenger = ScaffoldMessenger.of(context);

                        Future<bool> confirm(String title, String msg) async {
                          return await showDialog<bool>(
                                context: context,
                                builder:
                                    (ctx) => AlertDialog(
                                      title: Text(title),
                                      content: Text(msg),
                                      actions: [
                                        TextButton(
                                          onPressed:
                                              () => Navigator.pop(ctx, false),
                                          child: const Text('Batal'),
                                        ),
                                        TextButton(
                                          onPressed:
                                              () => Navigator.pop(ctx, true),
                                          child: const Text('Ya'),
                                        ),
                                      ],
                                    ),
                              ) ??
                              false;
                        }

                        if (value == 'delete') {
                          if (!await confirm(
                            'Hapus User',
                            'Yakin ingin menghapus user $email?',
                          )) {
                            return;
                          }
                          await _service.deleteProfile(id);
                          messenger.showSnackBar(
                            const SnackBar(content: Text('User berhasil dihapus')),
                          );
                        } else if (value == 'reset') {
                          if (!await confirm(
                            'Reset Password',
                            'Kirim email reset password ke $email?',
                          )) {
                            return;
                          }
                          await _service.sendResetPasswordEmail(email);
                          if (!mounted) return;
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Email reset dikirim'),
                            ),
                          );
                        } else if (value.startsWith('role_')) {
                          final newRole = value.split('_')[1];
                          if (!await confirm(
                            'Ubah Role',
                            'Ubah role user ini menjadi ${newRole.toUpperCase()}?',
                          )) {
                            return;
                          }
                          await _service.updateUserRole(id: id, role: newRole);
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                'Role diubah ke ${newRole.toUpperCase()}',
                              ),
                            ),
                          );
                        } else if (value.startsWith('status_')) {
                          final newStatus = value.split('_')[1];
                          String actionName =
                              newStatus == 'blocked' ? 'Blokir' : 'Aktifkan';
                          if (!await confirm(
                            '$actionName User',
                            'Yakin ingin melakukan tindakan ini?',
                          )) {
                            return;
                          }
                          await _service.updateUserStatus(
                            id: id,
                            status: newStatus,
                          );
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('Status user diubah ke $newStatus'),
                            ),
                          );
                        }
                      },
                      itemBuilder:
                          (context) => [
                            const PopupMenuItem(
                              enabled: false,
                              child: Text('Ubah Role'),
                            ),
                            if (role != 'mahasiswa')
                              const PopupMenuItem(
                                value: 'role_mahasiswa',
                                child: Text('Jadikan Mahasiswa'),
                              ),
                            if (role != 'dosen')
                              const PopupMenuItem(
                                value: 'role_dosen',
                                child: Text('Jadikan Dosen'),
                              ),
                            if (role != 'admin')
                              const PopupMenuItem(
                                value: 'role_admin',
                                child: Text('Jadikan Admin'),
                              ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              enabled: false,
                              child: Text('Ubah Status'),
                            ),
                            if (status != 'active')
                              PopupMenuItem(
                                value: 'status_active',
                                child: Text(
                                  'Approve / Aktifkan',
                                  style: TextStyle(color: scheme.secondary),
                                ),
                              ),
                            if (status != 'pending')
                              const PopupMenuItem(
                                value: 'status_pending',
                                child: Text('Set Pending (Approval)'),
                              ),
                            if (status != 'blocked')
                              PopupMenuItem(
                                value: 'status_blocked',
                                child: Text(
                                  'Blokir User',
                                  style: TextStyle(color: scheme.error),
                                ),
                              ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: 'reset',
                              child: Text('Reset Password'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(
                                'Hapus User',
                                style: TextStyle(color: scheme.error),
                              ),
                            ),
                          ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final Color? color;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chipColor = color ?? scheme.primary;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? scheme.onPrimary : scheme.onSurface,
        ),
      ),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: chipColor,
      backgroundColor: scheme.surface,
      side: BorderSide(color: scheme.outline.withValues(alpha: 0.2)),
    );
  }
}
