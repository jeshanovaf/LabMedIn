import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';
import 'package:labmedin/features/admin/admin_home_page.dart';
import 'package:labmedin/features/dosen/dosen_home_page.dart';
import 'package:labmedin/features/mahasiswa/mahasiswa_home_page.dart';
import 'package:labmedin/features/auth/login_page.dart';

class RoleRouter extends StatelessWidget {
  const RoleRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final service = SupabaseService();

    return FutureBuilder<String?>(
      future: service.getUserRoleOptimistic(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = service.currentUser;
        if (!snapshot.hasData || snapshot.data == null) {
          if (user == null) {
            return const LoginPage();
          } else {
            return const MahasiswaHomePage();
          }
        }

        switch (snapshot.data) {
          case 'admin':
            return const AdminHomePage();
          case 'dosen':
            return const DosenHomePage();
          case 'mahasiswa':
            return const MahasiswaHomePage();
          default:
            return const MahasiswaHomePage();
        }
      },
    );
  }
}
