import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';

class NoteEditPage extends StatefulWidget {
  final String id;
  final String initialText;
  const NoteEditPage({super.key, required this.id, required this.initialText});
  @override
  State<NoteEditPage> createState() => _NoteEditPageState();
}

class _NoteEditPageState extends State<NoteEditPage> {
  final _service = SupabaseService();
  late TextEditingController _controller;
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      backgroundColor: Colors.purple[100],
      appBar: AppBar(title: const Text('Buku Catatan')),
      body: Column(
        children: [
          const SizedBox(height: 8),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _LinedPaperPainter()),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: TextField(
                      controller: _controller,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Tulis catatan di sini...',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () async {
                await _service.updateNote(
                  id: widget.id,
                  text: _controller.text,
                );
                if (!mounted) return;
                Navigator.pop(context, true);
              },
              child: const Text('Simpan'),
            ),
          ),
        ],
      ),
    );
  }
}

class _LinedPaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFF5F3E9);
    canvas.drawRect(Offset.zero & size, bgPaint);
    final linePaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 1;
    const gap = 32.0;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
      y += gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
