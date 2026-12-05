import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/gradient_scaffold.dart';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class KuisPage extends StatefulWidget {
  const KuisPage({super.key});

  @override
  State<KuisPage> createState() => _KuisPageState();
}

class _KuisPageState extends State<KuisPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _currentQuestion = 0;
  int _selectedAnswer = -1;
  int _correctAnswers = 0;

  bool _answered = false;
  bool _kuisDimulai = false;

  // Menyimpan nomor soal yang dilewati
  final List<int> _soalDilewati = [];

  // Menandai proses mengulang soal yang dilewati
  bool _sedangMengulangSoal = false;

  // Urutan soal yang sedang diulang
  int _urutanSoalDilewati = 0;

  // Menandai semua soal sudah selesai dikerjakan
  bool _semuaSoalSelesai = false;

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'Manakah yang termasuk perangkat keras komputer?',
      'answers': ['Microsoft Word', 'Keyboard', 'Google Chrome', 'Windows'],
      'correctAnswer': 1,
    },
    {
      'question':
          'Perhatikan gambar berikut. Perangkat apakah yang ditampilkan?',
      'image': 'assets/images/komputer.jpg',
      'answers': ['Komputer', 'Printer', 'Scanner', 'Speaker'],
      'correctAnswer': 0,
    },
    {
      'question': 'Manakah yang termasuk sistem operasi?',
      'answers': ['Google Chrome', 'Microsoft Word', 'Windows', 'Keyboard'],
      'correctAnswer': 2,
    },
    {
      'question': 'Apa kepanjangan dari CPU?',
      'answers': [
        'Central Processing Unit',
        'Computer Personal Unit',
        'Central Program Utility',
        'Computer Processing User',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'Perangkat yang digunakan untuk mencetak dokumen adalah...',
      'answers': ['Monitor', 'Printer', 'Keyboard', 'Mouse'],
      'correctAnswer': 1,
    },
  ];

  Future<void> _checkAnswer() async {
    if (_selectedAnswer == -1 || _answered) return;

    final correctAnswer = _questions[_currentQuestion]['correctAnswer'];

    final isCorrect = _selectedAnswer == correctAnswer;

    setState(() {
      _answered = true;

      if (isCorrect) {
        _correctAnswers++;
      }
    });

    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(
        AssetSource(isCorrect ? 'audio/correct.mp3' : 'audio/wrong.mp3'),
      );
    } catch (e) {
      debugPrint('Gagal memutar suara: $e');
    }

    await Future.delayed(const Duration(milliseconds: 1000));

    if (!mounted) return;

    setState(() {
      if (_sedangMengulangSoal) {
        // Lanjut ke soal dilewati berikutnya
        _urutanSoalDilewati++;

        if (_urutanSoalDilewati < _soalDilewati.length) {
          _currentQuestion = _soalDilewati[_urutanSoalDilewati];

          _selectedAnswer = -1;
          _answered = false;
        } else {
          // Semua soal yang dilewati sudah dikerjakan
          _semuaSoalSelesai = true;
          _answered = true;
        }
      } else {
        // Lanjut ke soal utama berikutnya
        if (_currentQuestion < _questions.length - 1) {
          _currentQuestion++;
          _selectedAnswer = -1;
          _answered = false;
        } else {
          // Soal utama sudah selesai
          _mulaiPengulanganSoal();
        }
      }
    });
  }

  void _lewatiSoal() {
    if (_answered || _sedangMengulangSoal) return;

    setState(() {
      // Simpan nomor soal yang dilewati
      if (!_soalDilewati.contains(_currentQuestion)) {
        _soalDilewati.add(_currentQuestion);
      }

      // Jika masih ada soal utama berikutnya
      if (_currentQuestion < _questions.length - 1) {
        _currentQuestion++;
        _selectedAnswer = -1;
        _answered = false;
      } else {
        // Jika semua soal utama sudah dilewati/dikerjakan,
        // mulai mengulang soal yang dilewati
        _mulaiPengulanganSoal();
      }
    });
  }

  // Memulai pengerjaan ulang soal yang dilewati
  void _mulaiPengulanganSoal() {
    if (_soalDilewati.isEmpty) {
      _semuaSoalSelesai = true;
      _answered = true;
      return;
    }

    _sedangMengulangSoal = true;
    _urutanSoalDilewati = 0;
    _currentQuestion = _soalDilewati[0];
    _selectedAnswer = -1;
    _answered = false;
  }

  void _restartQuiz() {
    setState(() {
      // Acak urutan soal dan pilihan jawaban
      _questions.shuffle();

      for (var question in _questions) {
        final answers = List<String>.from(question['answers']);
        final correctAnswer = question['correctAnswer'];

        final correctText = answers[correctAnswer];

        answers.shuffle();
        question['answers'] = answers;
        question['correctAnswer'] = answers.indexOf(correctText);
      }

      // Reset seluruh proses kuis
      _currentQuestion = 0;
      _selectedAnswer = -1;
      _correctAnswers = 0;
      _answered = false;

      // Kosongkan daftar soal yang dilewati
      _soalDilewati.clear();

      // Reset proses pengulangan
      _sedangMengulangSoal = false;
      _urutanSoalDilewati = 0;
      _semuaSoalSelesai = false;
    });
  }

  Future<void> _selesaiKuis() async {
    try {
      await _audioPlayer.stop();

      // Memutar suara ketika kuis selesai
      await _audioPlayer.play(AssetSource('audio/finish.mp3'));

      await Future.delayed(const Duration(milliseconds: 1500));
    } catch (e) {
      debugPrint('Gagal memutar suara selesai: $e');
    }

    if (!mounted) return;
    _tampilkanHasilKuis();
  }

  void _tampilkanHasilKuis() {
    final int score = ((_correctAnswers / _questions.length) * 100).round();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 60,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Kuis Selesai! 🎉',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Jawaban benar: $_correctAnswers dari ${_questions.length}',
                  style: const TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 8),
                Text(
                  'Nilai: $score',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      _restartQuiz();
                    },
                    child: const Text('Ulangi Kuis'),
                  ),
                ),

                const SizedBox(height: 8),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      Navigator.pop(context);
                    },
                    child: const Text('Kembali ke Menu'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_kuisDimulai) {
      return GradientScaffold(
        title: 'Kuis',
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(gradient: AppColors.gradient),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 35,
                right: -30,
                child: CircleAvatar(
                  radius: 75,
                  backgroundColor: Colors.white.withOpacity(0.10),
                ),
              ),
              Positioned(
                bottom: 35,
                left: -35,
                child: CircleAvatar(
                  radius: 90,
                  backgroundColor: Colors.white.withOpacity(0.10),
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 115,
                        height: 115,
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Icon(
                          Icons.emoji_events_rounded,
                          color: Colors.white,
                          size: 70,
                        ),
                      ),
                      const SizedBox(height: 25),
                      const Text(
                        'Siap Tantang Dirimu? 🚀',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: AppColors.purple,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Pilihlah jawaban yang paling tepat dari setiap pertanyaan berikut. Kerjakan dengan teliti dan tunjukkan kemampuan terbaikmu!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await _audioPlayer.stop();

                            await _audioPlayer.play(
                              AssetSource('audio/klik.mp3'),
                            );

                            if (!mounted) return;

                            HapticFeedback.lightImpact();

                            setState(() {
                              _kuisDimulai = true;
                            });
                          },
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text(
                            'MULAI KUIS',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.purple,
                            foregroundColor: Colors.white,
                            elevation: 5,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final currentQuestion = _questions[_currentQuestion];

    final List<String> answers = List<String>.from(currentQuestion['answers']);

    final int correctAnswer = currentQuestion['correctAnswer'];

    final bool isLastQuestion = _currentQuestion == _questions.length - 1;

    return GradientScaffold(
      title: 'Kuis',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.purple.withOpacity(0.20),
                    blurRadius: 15,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SIAP UJI KEMAMPUANMU? 🚀',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Ayo Taklukkan Kuis!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Soal ${_currentQuestion + 1} dari ${_questions.length}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: (_currentQuestion + 1) / _questions.length,
                            minHeight: 7,
                            backgroundColor: Colors.white30,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 75,
                    height: 75,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.psychology_alt_rounded,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // TAMBAHKAN BAGIAN INI
            Text(
              'Pertanyaan ${_currentQuestion + 1}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.purple,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              currentQuestion['question'],
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 20),

            if (currentQuestion['image'] != null) ...[
              const SizedBox(height: 16),

              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  currentQuestion['image'],
                  width: double.infinity,
                  height: 190,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 20),
            ],

            ...List.generate(answers.length, (index) {
              final isSelected = _selectedAnswer == index;
              final isCorerectOption = index == correctAnswer;
              final isWrongSelected =
                  _answered && isSelected && !isCorerectOption;
              final showCorrect = _answered && isCorerectOption;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: _answered
                      ? null
                      : () async {
                          setState(() {
                            _selectedAnswer = index;
                          });

                          await _checkAnswer();
                        },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isWrongSelected
                          ? Colors.red.withOpacity(0.12)
                          : showCorrect
                          ? Colors.green.withOpacity(0.12)
                          : isSelected
                          ? AppColors.purple.withOpacity(0.10)
                          : Colors.white,

                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isWrongSelected
                            ? Colors.red
                            : showCorrect
                            ? Colors.green
                            : isSelected
                            ? AppColors.purple
                            : Colors.transparent,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isWrongSelected
                                  ? Colors.red
                                  : showCorrect
                                  ? Colors.green
                                  : isSelected
                                  ? AppColors.purple
                                  : AppColors.textGrey,
                              width: 1.5,
                            ),
                            color: isWrongSelected
                                ? Colors.red
                                : showCorrect
                                ? Colors.green
                                : isSelected
                                ? AppColors.purple
                                : Colors.transparent,
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  size: 17,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            answers[index],
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 10),

            // Tombol Lewati Soal
            if (!_answered && !_sedangMengulangSoal)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _lewatiSoal,
                  child: const Text('Lewati Soal'),
                ),
              ),

            // Tombol Finish setelah semua soal selesai
            if (_semuaSoalSelesai)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selesaiKuis,
                  child: const Text('Finish'),
                ),
              ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}
