import 'package:flutter/material.dart';
import '../../features/admin/admin_home_page.dart';
import '../../features/dosen/dosen_home_page.dart';
import '../../features/mahasiswa/mahasiswa_home_page.dart';

class AppRouter {
  static Widget getHomeByRole(String role) {
    switch (role) {
      case 'admin':
        return const AdminHomePage();
      case 'dosen':
        return const DosenHomePage();
      default:
        return const MahasiswaHomePage();
    }
  }
}
