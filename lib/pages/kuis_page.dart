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
    // SOAL 1
    {
      'question': 'Apa manfaat utama teknologi dalam kehidupan sehari-hari?',
      'answers': [
        'Mempersulit pekerjaan manusia',
        'Membantu pekerjaan menjadi lebih mudah',
        'Menghilangkan kebutuhan belajar',
        'Mengurangi komunikasi',
      ],
      'correctAnswer': 1,
    },

    // SOAL 2
    {
      'question':
          'Teknologi yang digunakan untuk berkomunikasi jarak jauh adalah...',
      'answers': ['Smartphone', 'Penggaris', 'Pensil', 'Buku tulis'],
      'correctAnswer': 0,
    },

    // SOAL 3
    {
      'question': 'Komponen komputer yang berfungsi menampilkan hasil pengolahan data adalah...',
      'answers': ['Keyboard', 'Mouse', 'Monitor', 'Scanner'],
      'correctAnswer': 2,
    },
    // SOAL 20 - GAMBAR
    {
      'question': 'Perhatikan gambar berikut. Ancaman keamanan digital apakah yang ditunjukkan?',
      'image': 'assets/images/phising_soal.png',
      'answers': ['Phishing', 'Browsing', 'Downloading', 'Printing'],
      'correctAnswer': 0,
    },

    // SOAL 4
    {
      'question': 'Manakah yang termasuk perangkat input?',
      'answers': ['Printer', 'Speaker', 'Monitor', 'Mouse'],
      'correctAnswer': 3,
    },

    // SOAL 5
    {
      'question': 'RAM pada komputer berfungsi untuk...',
      'answers': [
        'Menyimpan data sementara saat komputer bekerja',
        'Mencetak dokumen',
        'Menampilkan gambar',
        'Mengeluarkan suara',
      ],
      'correctAnswer': 0,
    },

    // SOAL 6
    {
      'question':
          'Berikut ini yang termasuk perangkat lunak aplikasi adalah...',
      'answers': ['Keyboard', 'Microsoft PowerPoint', 'Monitor', 'Processor'],
      'correctAnswer': 1,
    },

    // SOAL 7
    {
      'question': 'Siapakah yang bertugas memperbaiki komputer ketika mengalami kerusakan?',
      'answers': [
        'Brainware',
        'Pengguna biasa',
        'Teknisi komputer',
        'Pengunjung internet',
      ],
      'correctAnswer': 2,
    },

    // SOAL 17 - GAMBAR
    {
      'question': 'Perhatikan gambar berikut. Apa nama perangkat tersebut?',
      'image': 'assets/images/prosesor_soal.png',
      'answers': ['Processor', 'Mouse', 'Keyboard', 'Flashdisk'],
      'correctAnswer': 0,
    },

    // SOAL 8
    {
      'question': 'Tahapan pertama dalam cara kerja sistem komputer disebut...',
      'answers': ['Output', 'Storage', 'Process', 'Input'],
      'correctAnswer': 3,
    },

    // SOAL 9
    {
      'question': 'Jaringan komputer yang mencakup wilayah sangat luas antarnegara disebut...',
      'answers': ['LAN', 'WAN', 'PAN', 'Bluetooth'],
      'correctAnswer': 1,
    },

    // SOAL 10
    {
      'question': 'Apa kepanjangan dari Wi-Fi?',
      'answers': [
        'Wireless Fidelity',
        'Wide File',
        'Wire Finder',
        'Web Information',
      ],
      'correctAnswer': 0,
    },

    // SOAL 19 - GAMBAR
    {
      'question':
          'Perhatikan gambar berikut. Teknologi apakah yang ditunjukkan?',
      'image': 'assets/images/ai_soal.png',
      'answers': [
        'Teknologi penyimpanan',
        'Artificial Intelligence',
        'Perangkat input',
        'Jaringan kabel',
      ],
      'correctAnswer': 1,
    },

    // SOAL 11
    {
      'question':
          'Perangkat yang menghubungkan beberapa jaringan komputer adalah...',
      'answers': ['Keyboard', 'Monitor', 'Router', 'Printer'],
      'correctAnswer': 2,
    },

    // SOAL 12
    {
      'question': 'Teknologi AI memungkinkan komputer untuk...',
      'answers': [
        'Hanya menyimpan gambar',
        'Hanya mencetak dokumen',
        'Menggantikan seluruh perangkat keras',
        'Mempelajari pola dan membantu mengambil keputusan',
      ],
      'correctAnswer': 3,
    },

    // SOAL 13
    {
      'question': 'Manakah contoh penggunaan AI dalam kehidupan sehari-hari?',
      'answers': [
        'Asisten virtual yang memahami perintah suara',
        'Meja belajar',
        'Buku catatan',
        'Penggaris plastik',
      ],
      'correctAnswer': 0,
    },

    // SOAL 14
    {
      'question': 'Apa yang dimaksud dengan phishing?',
      'answers': [
        'Cara mempercepat komputer',
        'Upaya penipuan untuk mencuri informasi pribadi',
        'Kegiatan membuat dokumen',
        'Proses menghubungkan jaringan',
      ],
      'correctAnswer': 1,
    },

    // SOAL 16 - GAMBAR
    {
      'question': 'Perhatikan gambar berikut. Perangkat apakah yang digunakan untuk mencetak dokumen?',
      'image': 'assets/images/printer_soal.png',
      'answers': ['Monitor', 'Printer', 'Scanner', 'Speaker'],
      'correctAnswer': 1,
    },

    // SOAL 15
    {
      'question': 'Informasi berikut yang tidak boleh dibagikan sembarangan di internet adalah...',
      'answers': [
        'Nama mata pelajaran',
        'Hobi membaca',
        'Kata sandi akun',
        'Jenis musik kesukaan',
      ],
      'correctAnswer': 2,
    },

    // SOAL 18 - GAMBAR
    {
      'question': 'Perhatikan gambar berikut. Perangkat apakah yang digunakan untuk menghubungkan perangkat ke jaringan Wi-Fi?',
      'image': 'assets/images/router_soal.png',
      'answers': ['Printer', 'Scanner', 'Router', 'Monitor'],
      'correctAnswer': 2,
    },
  ];

  void _acakSoalDanJawaban() {
    // Mengacak urutan semua soal, termasuk soal bergambar
    _questions.shuffle();

    // Mengacak pilihan jawaban setiap soal
    for (var question in _questions) {
      final answers = List<String>.from(question['answers']);
      final correctAnswer = question['correctAnswer'];

      // Simpan teks jawaban yang benar
      final correctText = answers[correctAnswer];

      // Acak pilihan jawaban
      answers.shuffle();

      // Simpan kembali pilihan dan posisi jawaban benar
      question['answers'] = answers;
      question['correctAnswer'] = answers.indexOf(correctText);
    }
  }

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

  Future<bool> _konfirmasiKeluar() async {
    final hasil = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar dari Kuis?'),
          content: const Text(
            'Kamu masih mengerjakan kuis ini. Apakah kamu yakin ingin keluar?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Lanjut Kuis'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    return hasil ?? false;
  }

  void _restartQuiz() {
    setState(() {
      // Acak soal dan pilihan jawaban
      _acakSoalDanJawaban();

      // Reset kuis
      _currentQuestion = 0;
      _selectedAnswer = -1;
      _correctAnswers = 0;
      _answered = false;

      // Reset soal yang dilewati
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
                              _acakSoalDanJawaban();

                              _currentQuestion = 0;
                              _selectedAnswer = -1;
                              _correctAnswers = 0;
                              _answered = false;

                              _soalDilewati.clear();
                              _sedangMengulangSoal = false;
                              _urutanSoalDilewati = 0;
                              _semuaSoalSelesai = false;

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

   return PopScope(
  canPop: false,
  onPopInvokedWithResult: (didPop, result) async {
    if (didPop) return;

    final yakinKeluar = await _konfirmasiKeluar();

    if (yakinKeluar && mounted) {
      Navigator.pop(context);
    }
  },
  child: GradientScaffold(
    title: 'Kuis',
    onBack: () async {
      final yakinKeluar = await _konfirmasiKeluar();

      if (yakinKeluar && mounted) {
        Navigator.pop(context);
      }
    },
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
    ),
  );
  }
}