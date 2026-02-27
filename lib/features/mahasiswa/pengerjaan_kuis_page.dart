import 'dart:async';
import 'package:flutter/material.dart';
import 'package:labmedin/services/supabase_service.dart';

class PengerjaanKuisPage extends StatefulWidget {
  final String kuisId;
  final String judulKuis;
  final int durasiTotalMenit; // Optional usage

  const PengerjaanKuisPage({
    super.key,
    required this.kuisId,
    required this.judulKuis,
    this.durasiTotalMenit = 60,
  });

  @override
  State<PengerjaanKuisPage> createState() => _PengerjaanKuisPageState();
}

class _PengerjaanKuisPageState extends State<PengerjaanKuisPage> {
  final _service = SupabaseService();

  List<Map<String, dynamic>> _soalList = [];
  bool _isLoading = true;

  // Game State
  int _currentIndex = 0;
  int _currentScore = 0;
  int _currentXp = 0;
  int _streak = 0;

  // Timer State
  Timer? _timer;
  int _sisaWaktuDetik = 0;
  int _durasiAwalDetik = 0;

  // Answers State
  final List<Map<String, dynamic>> _detailJawaban = []; // For submission
  String? _selectedAnswerId; // For PG
  final TextEditingController _essayController = TextEditingController();

  bool _isAnswered = false; // To show feedback
  bool _isCorrect = false;
  bool _isSubmitting = false;
  int _poinDidapat = 0;

  @override
  void initState() {
    super.initState();
    _loadSoal();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadSoal() async {
    try {
      final data = await _service.getSoalByKuis(widget.kuisId);

      // Randomize questions order
      data.shuffle();

      // Randomize answers order for PG questions
      for (var soal in data) {
        if (soal['tipe'] == 'pg' && soal['jawaban'] is List) {
          final answers = List.from(soal['jawaban']);
          answers.shuffle();
          soal['jawaban'] = answers;
        }
      }

      setState(() {
        _soalList = data;
        _isLoading = false;
      });
      if (_soalList.isNotEmpty) {
        _startSoal(_currentIndex);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  void _startSoal(int index) {
    if (index >= _soalList.length) {
      _finishKuis();
      return;
    }

    final soal = _soalList[index];
    setState(() {
      _currentIndex = index;
      _durasiAwalDetik = (soal['durasi_detik'] as num?)?.toInt() ?? 60;
      _sisaWaktuDetik = _durasiAwalDetik;
      _isAnswered = false;
      _selectedAnswerId = null;
      _essayController.clear();
      _isCorrect = false;
      _poinDidapat = 0;
      _isSubmitting = false;
    });

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sisaWaktuDetik > 0) {
        setState(() => _sisaWaktuDetik--);
      } else {
        _submitJawaban(timeout: true);
      }
    });
  }

  Future<void> _submitJawaban({bool timeout = false}) async {
    if (_isSubmitting) return; // Prevent double submit
    setState(() => _isSubmitting = true);

    _timer?.cancel();

    final soal = _soalList[_currentIndex];
    final soalId = soal['id'].toString();
    final tipe = soal['tipe'];
    String jawabanUser = '';

    if (tipe == 'pg') {
      jawabanUser = _selectedAnswerId ?? '';
    } else {
      jawabanUser = _essayController.text;
    }

    if (jawabanUser.isEmpty && !timeout) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Isi jawaban dulu!')));
      _startTimer(); // Resume timer if not actually submitting
      return;
    }

    // Call Backend for validation & scoring
    try {
      final result = await _service.submitJawabanSoal(
        kuisId: widget.kuisId,
        soalId: soalId,
        jawabanUser: jawabanUser,
        sisaWaktuDetik: _sisaWaktuDetik,
        durasiAwalDetik: _durasiAwalDetik,
      );

      setState(() {
        _isAnswered = true;
        _isCorrect = result['is_correct'];
        _poinDidapat = (result['poin'] as num).toInt();

        if (_isCorrect) {
          _currentScore += _poinDidapat;
          _streak++;
          // Bonus XP per correct answer + streak bonus
          int xpGain = 10 + (_streak > 2 ? 5 : 0);
          _currentXp += xpGain;
        } else {
          _streak = 0;
        }
      });

      // Record detail for final submission
      _detailJawaban.add({
        'soal_id': soalId,
        'jawaban': jawabanUser,
        'is_correct': _isCorrect,
        'poin': _poinDidapat,
        'waktu': _durasiAwalDetik - _sisaWaktuDetik,
      });

      // Wait a bit showing feedback before next question
      await Future.delayed(const Duration(seconds: 2));
      _startSoal(_currentIndex + 1);
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error submit: $e')));
      }
    }
  }

  Future<void> _finishKuis() async {
    // Show Loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await _service.submitHasilKuis(
        kuisId: widget.kuisId,
        totalNilai: _currentScore,
        xpEarned: _currentXp,
        detailJawaban: _detailJawaban,
      );

      if (!mounted) return;
      Navigator.pop(context); // Close loading

      // Show Result Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultPage(
            score: _currentScore,
            xp: _currentXp,
            totalSoal: _soalList.length,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error finish: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_soalList.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Tidak ada soal di kuis ini.')),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final soal = _soalList[_currentIndex];
    final progress = (_currentIndex + 1) / _soalList.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.judulKuis),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            backgroundColor: scheme.surfaceContainerHighest,
            color: scheme.primary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Stats
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: scheme.shadow.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: scheme.outlineVariant.withOpacity(0.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    icon: Icons.star_rounded,
                    color: Colors.amber,
                    label: '$_currentScore',
                    subLabel: 'Poin',
                  ),
                  if (_streak > 1)
                    _buildStatItem(
                      icon: Icons.local_fire_department_rounded,
                      color: Colors.orange,
                      label: '$_streak',
                      subLabel: 'Streak',
                    ),
                  _buildStatItem(
                    icon: Icons.timer_rounded,
                    color: _sisaWaktuDetik < 10 ? scheme.error : scheme.primary,
                    label: '$_sisaWaktuDetik',
                    subLabel: 'Detik',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Question
            Text(
              'Soal ${_currentIndex + 1} / ${_soalList.length}',
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              soal['pertanyaan'] ?? '',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // Answer Input
            if (_isAnswered) _buildFeedback() else _buildInput(soal),

            const SizedBox(height: 24),
            if (!_isAnswered)
              ElevatedButton(
                onPressed: _isSubmitting ? null : () => _submitJawaban(),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                  disabledBackgroundColor: scheme.primary.withOpacity(0.6),
                  disabledForegroundColor: scheme.onPrimary,
                ),
                child: _isSubmitting
                    ? SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: scheme.onPrimary,
                          strokeWidth: 3,
                        ),
                      )
                    : const Text(
                        'Jawab',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required Color color,
    required String label,
    required String subLabel,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          subLabel,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildInput(Map<String, dynamic> soal) {
    final scheme = Theme.of(context).colorScheme;
    if (soal['tipe'] == 'pg') {
      final List jawaban = soal['jawaban'] ?? [];
      return Column(
        children: jawaban.map((j) {
          final id = j['id'].toString();
          final teks = j['teks_jawaban'].toString();
          final isSelected = _selectedAnswerId == id;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => setState(() => _selectedAnswerId = id),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? scheme.primaryContainer
                        : scheme.surface,
                    border: Border.all(
                      color: isSelected
                          ? scheme.primary
                          : scheme.outlineVariant,
                      width: isSelected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? scheme.primary : scheme.outline,
                            width: 2,
                          ),
                          color: isSelected ? scheme.primary : null,
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                size: 16,
                                color: scheme.onPrimary,
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          teks,
                          style: TextStyle(
                            fontSize: 16,
                            color: isSelected
                                ? scheme.onPrimaryContainer
                                : scheme.onSurface,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      );
    } else {
      return TextField(
        controller: _essayController,
        maxLines: 4,
        decoration: InputDecoration(
          hintText: 'Tulis jawaban Anda di sini...',
          filled: true,
          fillColor: scheme.surfaceContainerLowest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: scheme.outlineVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: scheme.primary, width: 2),
          ),
          contentPadding: const EdgeInsets.all(16),
        ),
      );
    }
  }

  Widget _buildFeedback() {
    final scheme = Theme.of(context).colorScheme;
    final soal = _soalList[_currentIndex];
    final isEsai = soal['tipe'] == 'esai';

    Color color;
    IconData icon;
    String text;
    String subText;

    if (isEsai) {
      color = scheme.primary;
      icon = Icons.info_rounded;
      text = 'Jawaban Disimpan';
      subText = 'Menunggu penilaian dosen';
    } else if (_isCorrect) {
      color = Colors.green; // Semantic success color
      icon = Icons.check_circle_rounded;
      text = 'Benar!';
      subText = '+$_poinDidapat Poin';
    } else {
      color = scheme.error;
      icon = Icons.cancel_rounded;
      text = 'Salah';
      subText = 'Tetap semangat!';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 64),
          const SizedBox(height: 16),
          Text(
            text,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subText,
            style: TextStyle(
              fontSize: 16,
              color: color.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class ResultPage extends StatelessWidget {
  final int score;
  final int xp;
  final int totalSoal;

  const ResultPage({
    super.key,
    required this.score,
    required this.xp,
    required this.totalSoal,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Kuis')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.amber.withOpacity(0.1),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  size: 80,
                  color: Colors.amber,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Kuis Selesai!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kamu telah menyelesaikan semua soal',
                style: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Score Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.shadow.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: scheme.outlineVariant.withOpacity(0.5),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'Total Skor',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$score',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bolt,
                            size: 20,
                            color: scheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '+$xp XP Didapat',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Back to previous menu
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Kembali ke Menu',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
