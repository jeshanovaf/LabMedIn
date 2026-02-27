import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class KalkulatorLeukositPage extends StatefulWidget {
  const KalkulatorLeukositPage({super.key});
  @override
  State<KalkulatorLeukositPage> createState() => _KalkulatorLeukositPageState();
}

class _KalkulatorLeukositPageState extends State<KalkulatorLeukositPage> {
  final _wbcController = TextEditingController();
  final _totalCellsController = TextEditingController(text: '100');
  final _basofilController = TextEditingController();
  final _eosinofilController = TextEditingController();
  final _batangController = TextEditingController();
  final _segmenController = TextEditingController();
  final _limfositController = TextEditingController();
  final _monositController = TextEditingController();
  List<DataRow> _rows = [];
  final List<Map<String, String>> _normal = const [
    {'sel': 'Basofil', 'pct': '0-2', 'abs': '0.0-0.2'},
    {'sel': 'Eosinofil', 'pct': '0-4', 'abs': '0.0-0.4'},
    {'sel': 'Neutrofil Batang', 'pct': '0-6', 'abs': '0.0-0.7'},
    {'sel': 'Neutrofil Segmen', 'pct': '35-71', 'abs': '1.5-7.4'},
    {'sel': 'Limfosit', 'pct': '24-44', 'abs': '1.0-4.4'},
    {'sel': 'Monosit', 'pct': '1-10', 'abs': '0.1-1.0'},
  ];

  double _parse(TextEditingController c) {
    final v = double.tryParse(c.text.replaceAll(',', '.')) ?? 0;
    return v;
  }

  @override
  void initState() {
    super.initState();
    _wbcController.addListener(_hitung);
    _totalCellsController.addListener(_hitung);
    _basofilController.addListener(_hitung);
    _eosinofilController.addListener(_hitung);
    _batangController.addListener(_hitung);
    _segmenController.addListener(_hitung);
    _limfositController.addListener(_hitung);
    _monositController.addListener(_hitung);
    _hitung();
  }

  void _hitung() {
    final totalCells = _parse(_totalCellsController);
    final wbc = _parse(_wbcController);
    final items = [
      ('Basofil', _parse(_basofilController), '0-2', '0.0-0.2'),
      ('Eosinofil', _parse(_eosinofilController), '0-4', '0.0-0.4'),
      ('Neutrofil Batang', _parse(_batangController), '0-6', '0.0-0.7'),
      ('Neutrofil Segmen', _parse(_segmenController), '35-71', '1.5-7.4'),
      ('Limfosit', _parse(_limfositController), '24-44', '1.0-4.4'),
      ('Monosit', _parse(_monositController), '1-10', '0.1-1.0'),
    ];
    final totalCount = items.fold<double>(0, (p, e) => p + e.$2);
    final base = totalCells > 0
        ? totalCells
        : (totalCount > 0 ? totalCount : 100);
    final rows = items.map((e) {
      final pct = base > 0 ? (e.$2 / base * 100) : 0;
      final abs = wbc > 0 ? (wbc * pct / 100) : 0;
      final absStr = wbc > 0 ? abs.toStringAsFixed(2) : e.$4;
      return DataRow(
        cells: [
          DataCell(Text(e.$1)),
          DataCell(Text('${pct.toStringAsFixed(2)}%')),
          DataCell(Text(e.$3)),
          DataCell(Text(absStr)),
        ],
      );
    }).toList();
    setState(() => _rows = rows);
  }

  void _copy() {
    final sb = StringBuffer();
    sb.writeln('Sel\tHasil\tNilai Normal (%)\tAbsolute Number (x10^9/L)');
    for (final r in _rows) {
      final jenis = (r.cells[0].child as Text).data ?? '';
      final pct = (r.cells[1].child as Text).data ?? '';
      final normal = (r.cells[2].child as Text).data ?? '';
      final abs = (r.cells[3].child as Text).data ?? '';
      sb.writeln('$jenis\t$pct\t$normal\t$abs');
    }
    Clipboard.setData(ClipboardData(text: sb.toString()));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Hasil disalin')));
  }

  void _reset() {
    _wbcController.clear();
    _totalCellsController.text = '100';
    _basofilController.clear();
    _eosinofilController.clear();
    _batangController.clear();
    _segmenController.clear();
    _limfositController.clear();
    _monositController.clear();
    _hitung();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget buildInput(TextEditingController controller, String label) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              filled: true,
              fillColor: scheme.surface,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: scheme.primary),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              isDense: true,
            ),
            onChanged: (_) => _hitung(),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kalkulator Leukosit')),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Section 1: Parameter Utama
              Card(
                elevation: 0,
                color: scheme.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Parameter Utama',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: buildInput(
                              _wbcController,
                              'Leukosit (x10⁹/L)',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: buildInput(
                              _totalCellsController,
                              'Total Sel Dihitung',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Section 2: Input Sel
              Card(
                elevation: 0,
                color: scheme.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jenis Sel',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.6, // Adjust height of grid items
                        children: [
                          buildInput(_basofilController, 'Basofil'),
                          buildInput(_eosinofilController, 'Eosinofil'),
                          buildInput(_batangController, 'Neutrofil Batang'),
                          buildInput(_segmenController, 'Neutrofil Segmen'),
                          buildInput(_limfositController, 'Limfosit'),
                          buildInput(_monositController, 'Monosit'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _hitung,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: scheme.primary,
                        foregroundColor: scheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.calculate),
                      label: const Text('Hitung'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _copy,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: scheme.secondary,
                        foregroundColor: scheme.onSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.copy),
                      label: const Text('Salin'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _reset,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(color: scheme.error),
                        foregroundColor: scheme.error,
                      ),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Results
              if (_rows.isNotEmpty)
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hasil Perhitungan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columnSpacing: 16,
                            headingRowHeight: 40,
                            dataRowMinHeight: 36,
                            dataRowMaxHeight: 48,
                            columns: const [
                              DataColumn(label: Text('Jenis Sel')),
                              DataColumn(label: Text('Hasil (%)')),
                              DataColumn(label: Text('Normal (%)')),
                              DataColumn(label: Text('Absolut (x10⁹/L)')),
                            ],
                            rows: _rows,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 16),

              // Reference Table (Collapsible or just static)
              ExpansionTile(
                title: const Text(
                  'Tabel Nilai Rujukan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columnSpacing: 24,
                      headingRowHeight: 32,
                      dataRowMinHeight: 32,
                      dataRowMaxHeight: 32,
                      columns: const [
                        DataColumn(label: Text('Jenis Sel')),
                        DataColumn(label: Text('Nilai Normal (%)')),
                        DataColumn(label: Text('Absolut (x10⁹/L)')),
                      ],
                      rows: _normal
                          .map(
                            (n) => DataRow(
                              cells: [
                                DataCell(Text(n['sel']!)),
                                DataCell(Text(n['pct']!)),
                                DataCell(Text(n['abs']!)),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
