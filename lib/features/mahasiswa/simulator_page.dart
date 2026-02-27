import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class SimulatorPage extends StatefulWidget {
  const SimulatorPage({super.key});

  @override
  State<SimulatorPage> createState() => _SimulatorPageState();
}

enum SimStage { preparation, dropping, observation, result }

class _SimulatorPageState extends State<SimulatorPage>
    with TickerProviderStateMixin {
  SimStage _stage = SimStage.preparation;

  // Observation State
  final TransformationController _viewController = TransformationController();
  double _focusValue = 1.0; // 1.0 = sharp, 0.0 = blurry
  final List<Point<double>> _cells = [];
  final Set<int> _markedCells = {}; // Indices of counted cells
  final Random _rng = Random();
  // int _targetCount = 0; // System generated count

  // Animation for Pipette
  bool _pipetteFilled = false;
  bool _chamberFilled = false;

  @override
  void initState() {
    super.initState();
    _generateCells();
  }

  void _generateCells() {
    _cells.clear();
    _markedCells.clear();
    // Generate ~100 cells scattered in the grid area (1000x1000 units)
    for (int i = 0; i < 150; i++) {
      _cells.add(Point(_rng.nextDouble() * 1000, _rng.nextDouble() * 1000));
    }
    // _targetCount = _cells.length;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulator Hemometer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _stage = SimStage.preparation;
                _pipetteFilled = false;
                _chamberFilled = false;
                _generateCells();
                _focusValue = 0.5;
                _viewController.value = Matrix4.identity();
              });
            },
          ),
        ],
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
        child: Column(
          children: [
            // Top Status Bar
            Container(
              padding: const EdgeInsets.all(16),
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Stage: ${_stage.name.toUpperCase()}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (_stage == SimStage.observation)
                    Text(
                      'Count: ${_markedCells.length}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: scheme.primary,
                      ),
                    ),
                ],
              ),
            ),

            Expanded(child: _buildStageContent()),

            if (_stage == SimStage.observation) _buildControlPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildStageContent() {
    switch (_stage) {
      case SimStage.preparation:
        return _buildPreparationStage();
      case SimStage.dropping:
        return _buildDroppingStage();
      case SimStage.observation:
        return _buildObservationStage();
      case SimStage.result:
        return _buildResultStage();
    }
  }

  // --- STAGE 1: PREPARATION (Pipetting) ---
  Widget _buildPreparationStage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Tarik Pipet ke Sampel Darah',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              DragTarget<String>(
                onAcceptWithDetails: (data) {
                  setState(() => _pipetteFilled = true);
                },
                builder: (context, candidates, rejects) {
                  return Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 204 / 255),
                      shape: BoxShape.circle,
                      border: candidates.isNotEmpty
                          ? Border.all(color: Colors.blue, width: 3)
                          : null,
                    ),
                    child: const Center(
                      child: Text(
                        'Sampel\nDarah',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
              Draggable<String>(
                data: 'pipette',
                feedback: const Icon(
                  Icons.colorize,
                  size: 60,
                  color: Colors.black,
                ),
                childWhenDragging: Opacity(
                  opacity: 0.5,
                  child: _buildPipette(),
                ),
                child: _buildPipette(),
              ),
            ],
          ),
          const SizedBox(height: 40),
          if (_pipetteFilled)
            ElevatedButton(
              onPressed: () => setState(() => _stage = SimStage.dropping),
              child: const Text('Lanjut ke Penetesan'),
            ),
        ],
      ),
    );
  }

  Widget _buildPipette() {
    return Column(
      children: [
        Icon(
          Icons.colorize,
          size: 60,
          color: _pipetteFilled ? Colors.red : Colors.grey,
        ),
        Text(_pipetteFilled ? 'Terisi' : 'Kosong'),
      ],
    );
  }

  // --- STAGE 2: DROPPING ---
  Widget _buildDroppingStage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Ketuk Cover Glass untuk meneteskan sampel',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () {
              setState(() {
                _chamberFilled = true;
                Future.delayed(const Duration(milliseconds: 1500), () {
                  setState(() => _stage = SimStage.observation);
                });
              });
            },
            child: Container(
              width: 300,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                border: Border.all(color: Colors.grey[600]!, width: 2),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Grid lines hint
                  CustomPaint(
                    size: const Size(200, 100),
                    painter: GridHintPainter(),
                  ),
                  // Cover glass
                  Container(
                    width: 220,
                    height: 120,
                    color: Colors.blue.withValues(alpha: 26 / 255),
                    child: Center(
                      child: Text(
                        'Cover Glass',
                        style: TextStyle(color: Colors.blue[900]),
                      ),
                    ),
                  ),
                  if (_chamberFilled)
                    AnimatedContainer(
                      duration: const Duration(seconds: 1),
                      width: 200,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 77 / 255),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- STAGE 3: OBSERVATION (Microscope) ---
  Widget _buildObservationStage() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            // Viewport Mask (Circular)
            Center(
              child: Container(
                width: constraints.maxWidth * 0.9,
                height: constraints.maxWidth * 0.9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(width: 20, color: Colors.black87),
                  color: Colors.white,
                  boxShadow: const [
                    BoxShadow(blurRadius: 20, color: Colors.black45),
                  ],
                ),
                child: ClipOval(
                  child: InteractiveViewer(
                    transformationController: _viewController,
                    minScale: 0.5,
                    maxScale: 4.0, // 10x to 40x simulation
                    boundaryMargin: const EdgeInsets.all(500),
                    child: GestureDetector(
                      onTapUp: _handleCellTap,
                      child: Stack(
                        children: [
                          // 1. The Grid & Cells
                          SizedBox(
                            width: 1000,
                            height: 1000,
                            child: CustomPaint(
                              painter: NeubauerGridPainter(
                                cells: _cells,
                                markedIndices: _markedCells,
                                focus: _focusValue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Focus overlay (Blur)
            IgnorePointer(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: (1.0 - _focusValue) * 10,
                  sigmaY: (1.0 - _focusValue) * 10,
                ),
                child: Container(color: Colors.transparent),
              ),
            ),
          ],
        );
      },
    );
  }

  void _handleCellTap(TapUpDetails details) {
    if (_focusValue < 0.8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gambar terlalu buram! Atur fokus dulu.'),
          duration: Duration(milliseconds: 500),
        ),
      );
      return;
    }
    // We need coordinates relative to the 1000x1000 grid.
    // This is tricky with InteractiveViewer.
    // Instead, we trust the localPosition of the child GestureDetector which wraps the 1000x1000 CustomPaint.

    final localPos = details.localPosition;

    // Find nearest cell within hit radius
    double minDist = 30.0; // Hit radius
    int? hitIndex;

    for (int i = 0; i < _cells.length; i++) {
      final cell = _cells[i];
      final dist = sqrt(
        pow(cell.x - localPos.dx, 2) + pow(cell.y - localPos.dy, 2),
      );
      if (dist < minDist) {
        minDist = dist;
        hitIndex = i;
      }
    }

    if (hitIndex != null) {
      setState(() {
        if (_markedCells.contains(hitIndex)) {
          // Optional: Unmark? No, usually just count.
        } else {
          _markedCells.add(hitIndex!);
        }
      });
    }
  }

  Widget _buildControlPanel() {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Text('Focus'),
              Expanded(
                child: Slider(
                  value: _focusValue,
                  min: 0.0,
                  max: 1.0,
                  onChanged: (v) => setState(() => _focusValue = v),
                ),
              ),
              const Icon(Icons.remove_red_eye),
            ],
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => setState(() => _stage = SimStage.result),
            style: ElevatedButton.styleFrom(
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
            ),
            child: const Text('Selesai Menghitung'),
          ),
        ],
      ),
    );
  }

  // --- STAGE 4: RESULT ---
  Widget _buildResultStage() {
    final count = _markedCells.length;
    final faktor = 20.0; // Example
    final volume = 0.4; // Example
    final result = (count * faktor) / volume;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.check_circle, size: 80, color: Colors.green),
          const SizedBox(height: 20),
          Text(
            'Hasil Perhitungan',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _rowResult('Sel Dihitung', '$count'),
                  const Divider(),
                  _rowResult('Faktor Pengenceran', '$faktor'),
                  const Divider(),
                  _rowResult('Volume Kamar', '$volume mm³'),
                  const Divider(thickness: 2),
                  _rowResult(
                    'Total Sel',
                    '${result.toStringAsFixed(0)} /mm³',
                    isBold: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            r'Rumus: Total = (Sel x Faktor) / Volume',
            style: TextStyle(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, {
                'total_sel': count,
                'hasil_akhir': result,
              });
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            ),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  Widget _rowResult(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 18 : 14,
            ),
          ),
        ],
      ),
    );
  }
}

// --- PAINTERS ---

class GridHintPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 1;
    // Draw simple grid hint
    for (double i = 0; i < size.width; i += 20) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NeubauerGridPainter extends CustomPainter {
  final List<Point<double>> cells;
  final Set<int> markedIndices;
  final double focus;

  NeubauerGridPainter({
    required this.cells,
    required this.markedIndices,
    required this.focus,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Draw Grid Lines (Neubauer Pattern)
    final int gridAlpha = ((0.5 * focus) * 255).round().clamp(0, 255).toInt();
    final gridPaint = Paint()
      ..color = Colors.black.withValues(alpha: gridAlpha / 255)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Outer box
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), gridPaint);

    // 3x3 Large squares
    for (int i = 1; i < 3; i++) {
      canvas.drawLine(Offset(w / 3 * i, 0), Offset(w / 3 * i, h), gridPaint);
      canvas.drawLine(Offset(0, h / 3 * i), Offset(w, h / 3 * i), gridPaint);
    }

    // Fine grid in center (RBC area) - 5x5 small squares inside center square
    final centerRect = Rect.fromLTWH(w / 3, h / 3, w / 3, h / 3);
    final int fineAlpha = ((0.3 * focus) * 255).round().clamp(0, 255).toInt();
    final finePaint = Paint()
      ..color = Colors.black.withValues(alpha: fineAlpha / 255)
      ..strokeWidth = 1.0;

    // Draw 5 vertical and 5 horizontal lines in center square
    double cw = centerRect.width;
    double ch = centerRect.height;
    for (int i = 1; i < 5; i++) {
      canvas.drawLine(
        Offset(centerRect.left + cw / 5 * i, centerRect.top),
        Offset(centerRect.left + cw / 5 * i, centerRect.bottom),
        finePaint,
      );
      canvas.drawLine(
        Offset(centerRect.left, centerRect.top + ch / 5 * i),
        Offset(centerRect.right, centerRect.top + ch / 5 * i),
        finePaint,
      );
    }

    // 2. Draw Cells
    final int cellAlpha = ((0.8 * focus) * 255).round().clamp(0, 255).toInt();
    final cellPaint = Paint()
      ..color = Colors.purple.withValues(alpha: cellAlpha / 255);
    final markedPaint = Paint()..color = Colors.red;

    for (int i = 0; i < cells.length; i++) {
      final cell = cells[i];
      // Draw cell
      canvas.drawCircle(Offset(cell.x, cell.y), 4.0, cellPaint);

      // Draw marker if tapped
      if (markedIndices.contains(i)) {
        canvas.drawCircle(Offset(cell.x, cell.y), 6.0, markedPaint);
        // Draw tick
        final textPainter = TextPainter(
          text: const TextSpan(
            text: '✓',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(cell.x - 4, cell.y - 6));
      }
    }
  }

  @override
  bool shouldRepaint(covariant NeubauerGridPainter oldDelegate) {
    return oldDelegate.markedIndices.length != markedIndices.length ||
        oldDelegate.focus != focus;
  }
}
