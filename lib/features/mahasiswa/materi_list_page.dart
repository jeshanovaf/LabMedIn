import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';

class MateriListPage extends StatelessWidget {
  const MateriListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = SupabaseService();

    return Scaffold(
      appBar: AppBar(title: const Text('Materi')),
      body: FutureBuilder(
        future: service.getMateri(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final materi = snapshot.data!;

          return ListView.builder(
            itemCount: materi.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(materi[index]['judul']),
                subtitle: Text(materi[index]['deskripsi'] ?? ''),
              );
            },
          );
        },
      ),
    );
  }
}
