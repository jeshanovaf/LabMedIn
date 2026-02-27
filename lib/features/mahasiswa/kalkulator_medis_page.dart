import 'package:flutter/material.dart';

class KalkulatorMedisPage extends StatefulWidget {
  const KalkulatorMedisPage({super.key});
  @override
  State<KalkulatorMedisPage> createState() => _KalkulatorMedisPageState();
}

class _KalkulatorMedisPageState extends State<KalkulatorMedisPage> {
  final _inputController = TextEditingController();
  String _result = '';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kalkulator Medis')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _inputController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Masukkan nilai'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                final v = double.tryParse(_inputController.text) ?? 0;
                setState(() => _result = (v * 1.5).toStringAsFixed(2));
              },
              child: const Text('Hitung'),
            ),
            const SizedBox(height: 12),
            Text('Hasil: $_result'),
          ],
        ),
      ),
    );
  }
}
