import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:audioplayers/audioplayers.dart';

class PemutarVideoPage extends StatefulWidget {
  final String judul;
  final String assetPath;

  const PemutarVideoPage({
    super.key,
    required this.judul,
    required this.assetPath,
  });

  @override
  State<PemutarVideoPage> createState() => _PemutarVideoPageState();
}

class _PemutarVideoPageState extends State<PemutarVideoPage> {
  late final VideoPlayerController _controller;
  late final Future<void> _inisialisasiVideo;
  Timer? _timerCekWaktu;
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Pengaturan aktivitas interaktif di tengah video
  int _nomorAktivitasBerikutnya = 0;
  bool _dialogAktivitasTampil = false;

  // Waktu sementara untuk memunculkan pertanyaan
  Duration get _waktuAktivitas {
    return Duration(
      milliseconds: _controller.value.duration.inMilliseconds ~/ 2,
    );
  }

  @override
  void initState() {
    super.initState();

    _controller = VideoPlayerController.asset(widget.assetPath);

    _inisialisasiVideo = _controller.initialize().then((_) {
      if (!mounted) return;

      // Memeriksa posisi video setiap 200 milidetik
      _timerCekWaktu = Timer.periodic(const Duration(milliseconds: 200), (_) {
        _cekWaktuAktivitas();
      });
    });
  }

  void _cekWaktuAktivitas() {
    if (!mounted ||
        _dialogAktivitasTampil ||
        !_controller.value.isInitialized) {
      return;
    }

    final posisiVideo = _controller.value.position;
    final durasiVideo = _controller.value.duration;

    if (!_controller.value.isPlaying) return;

    // Soal muncul pada 25%, 50%, dan 75% durasi video.
    const titikAktivitas = [0.25, 0.50, 0.75];

    if (_nomorAktivitasBerikutnya >= 3) return;

    final waktuMuncul = Duration(
      milliseconds:
          (durasiVideo.inMilliseconds *
                  titikAktivitas[_nomorAktivitasBerikutnya])
              .round(),
    );

    if (posisiVideo >= waktuMuncul) {
      final nomorSoal = _nomorAktivitasBerikutnya;

      _nomorAktivitasBerikutnya++;
      _dialogAktivitasTampil = true;

      _controller.pause();

      _tampilkanAktivitasDiVideo(nomorSoal);
    }
  }

  Future<void> _putarEfek(String namaFile) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('audio/$namaFile'));
    } catch (e) {
      debugPrint('Gagal memutar efek suara: $e');
    }
  }

  Future<void> _tampilkanAktivitasDiVideo(int nomorSoal) async {
    int? jawabanDipilih;
    String? pesan;
    bool jawabanBenar = false;

    // DAFTAR SOAL SETIAP VIDEO
    // Kamu bisa mengubah pertanyaan, pilihan, dan jawaban benar di sini.
    late final List<Map<String, dynamic>> daftarSoal;

    print('JUDUL VIDEO: ${widget.judul}');
    switch (widget.judul) {
      case 'Pengertian Teknologi':
        daftarSoal = [
          {
            'pertanyaan': 'Apa yang dimaksud dengan teknologi?',
            'pilihan': [
              'Alat dan cara untuk membantu pekerjaan manusia',
              'Kegiatan bermain tanpa tujuan',
              'Alat yang hanya digunakan untuk hiburan',
              'Kegiatan yang tidak membutuhkan pengetahuan',
            ],
            'jawabanBenar': 0,
          },
          {
            'pertanyaan': 'Apa tujuan utama penggunaan teknologi?',
            'pilihan': [
              'Membuat pekerjaan semakin sulit',
              'Mempermudah aktivitas manusia',
              'Mengurangi komunikasi',
              'Menghambat pekerjaan',
            ],
            'jawabanBenar': 1,
          },
          {
            'pertanyaan':
                'Manakah contoh teknologi dalam kehidupan sehari-hari?',
            'pilihan': [
              'Batu dan pasir',
              'Daun dan ranting',
              'Smartphone dan komputer',
              'Air dan tanah',
            ],
            'jawabanBenar': 2,
          },
        ];
        break;

      case 'Perkembangan Teknologi':
        daftarSoal = [
          {
            'pertanyaan': 'Bagaimana manusia berkomunikasi pada zaman dahulu?',
            'pilihan': [
              'Menggunakan video call',
              'Menggunakan surat',
              'Menggunakan media sosial',
              'Menggunakan email',
            ],
            'jawabanBenar': 1,
          },
          {
            'pertanyaan':
                'Apa contoh perkembangan teknologi komunikasi saat ini?',
            'pilihan': [
              'Mesin tik',
              'Surat tulisan tangan',
              'Panggilan video melalui smartphone',
              'Kentongan',
            ],
            'jawabanBenar': 2,
          },
          {
            'pertanyaan': 'Apa dampak perkembangan teknologi komunikasi?',
            'pilihan': [
              'Komunikasi menjadi lebih mudah dan cepat',
              'Komunikasi menjadi semakin sulit',
              'Manusia tidak bisa bertukar informasi',
              'Jarak komunikasi semakin terbatas',
            ],
            'jawabanBenar': 0,
          },
        ];
        break;

      case 'Manfaat Teknologi':
        daftarSoal = [
          {
            'pertanyaan': 'Apa manfaat teknologi dalam bidang pendidikan?',
            'pilihan': [
              'Membatasi sumber belajar',
              'Mempermudah mencari informasi pembelajaran',
              'Menghilangkan kegiatan belajar',
              'Membuat siswa tidak perlu membaca',
            ],
            'jawabanBenar': 1,
          },
          {
            'pertanyaan': 'Bagaimana teknologi membantu pekerjaan manusia?',
            'pilihan': [
              'Membuat pekerjaan lebih lama',
              'Menghambat penyelesaian tugas',
              'Membantu pekerjaan menjadi lebih efektif',
              'Mengurangi semua aktivitas manusia',
            ],
            'jawabanBenar': 2,
          },
          {
            'pertanyaan':
                'Apa contoh pemanfaatan teknologi dalam kehidupan sehari-hari?',
            'pilihan': [
              'Menggunakan aplikasi peta untuk mencari lokasi',
              'Menghindari semua informasi',
              'Tidak menggunakan alat komunikasi',
              'Mengirim pesan melalui batu',
            ],
            'jawabanBenar': 0,
          },
        ];
        break;

      case 'Kecerdasan Buatan':
        daftarSoal = [
          {
            'pertanyaan':
                'Apa yang dimaksud dengan Artificial Intelligence (AI)?',
            'pilihan': [
              'Teknologi yang membuat komputer mampu meniru kecerdasan manusia',
              'Perangkat untuk mencetak dokumen',
              'Alat untuk menyimpan listrik',
              'Jaringan untuk menghubungkan kabel',
            ],
            'jawabanBenar': 0,
          },
          {
            'pertanyaan':
                'Manakah contoh penerapan AI dalam kehidupan sehari-hari?',
            'pilihan': [
              'Penggaris untuk mengukur',
              'Asisten virtual yang memahami perintah suara',
              'Buku untuk mencatat',
              'Meja untuk belajar',
            ],
            'jawabanBenar': 1,
          },
          {
            'pertanyaan': 'Apa kemampuan AI dalam mengolah data?',
            'pilihan': [
              'Hanya mencetak data',
              'Menghapus semua informasi',
              'Mempelajari pola dari data',
              'Menggantikan seluruh perangkat komputer',
            ],
            'jawabanBenar': 2,
          },
        ];
        break;

      case 'Jaringan dan Internet':
        daftarSoal = [
          {
            'pertanyaan': 'Apa yang dimaksud dengan jaringan komputer?',
            'pilihan': [
              'Kumpulan komputer yang saling terhubung untuk berbagi informasi',
              'Kumpulan buku dalam perpustakaan',
              'Alat untuk mencetak gambar',
              'Program untuk menggambar',
            ],
            'jawabanBenar': 0,
          },
          {
            'pertanyaan': 'Apa fungsi utama internet?',
            'pilihan': [
              'Memperbesar ukuran komputer',
              'Menghubungkan pengguna untuk bertukar informasi',
              'Mengisi daya baterai',
              'Mencetak dokumen secara otomatis',
            ],
            'jawabanBenar': 1,
          },
          {
            'pertanyaan': 'Jaringan komputer yang mencakup wilayah kecil seperti sekolah atau rumah disebut...',
            'pilihan': ['WAN', 'MAN', 'LAN', 'Internet'],
            'jawabanBenar': 2,
          },
        ];
        break;

      case 'Keamanan Digital':
        daftarSoal = [
          {
            'pertanyaan': 'Apa tujuan utama keamanan digital?',
            'pilihan': [
              'Melindungi data dan informasi pribadi',
              'Membagikan kata sandi kepada orang lain',
              'Mempermudah penipuan online',
              'Menghapus semua aplikasi',
            ],
            'jawabanBenar': 0,
          },
          {
            'pertanyaan':
                'Apa yang harus dilakukan ketika menerima tautan mencurigakan?',
            'pilihan': [
              'Langsung membukanya',
              'Membagikannya kepada teman',
              'Memasukkan kata sandi',
              'Tidak membukanya dan memeriksa sumbernya',
            ],
            'jawabanBenar': 3,
          },
          {
            'pertanyaan': 'Manakah contoh cara menjaga keamanan akun?',
            'pilihan': [
              'Menggunakan kata sandi yang mudah ditebak',
              'Membagikan kata sandi kepada teman',
              'Menggunakan kata sandi yang kuat dan unik',
              'Menggunakan kata sandi yang sama untuk semua akun',
            ],
            'jawabanBenar': 2,
          },
        ];
        break;

      default:
        daftarSoal = [
          {
            'pertanyaan': 'Apa salah satu manfaat teknologi?',
            'pilihan': [
              'Mempermudah aktivitas manusia',
              'Mempersulit komunikasi',
              'Menghambat pekerjaan',
              'Membatasi informasi',
            ],
            'jawabanBenar': 0,
          },
        ];
    }

    final hasil = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final soal = daftarSoal[nomorSoal];
            final List<String> pilihan = List<String>.from(soal['pilihan']);

            final int kunciJawaban = soal['jawabanBenar'];

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Color(0xFF6A35D9)),
                  SizedBox(width: 8),
                  Expanded(child: Text('Aktivitas Interaktif')),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pertanyaan ${nomorSoal + 1} dari ${daftarSoal.length}',
                    style: const TextStyle(
                      color: Color(0xFF6A35D9),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    soal['pertanyaan'],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),

                  ...List.generate(pilihan.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: jawabanBenar
                              ? null
                              : () async {
                                  final benar = index == kunciJawaban;

                                  if (benar) {
                                    setDialogState(() {
                                      jawabanDipilih = index;
                                      jawabanBenar = true;
                                      pesan = 'Benar! Jawaban kamu tepat 🎉';
                                    });

                                    await _putarEfek('correct.mp3');

                                    await Future.delayed(
                                      const Duration(milliseconds: 1000),
                                    );

                                    if (!dialogContext.mounted) return;
                                    Navigator.pop(dialogContext, true);
                                  } else {
                                    setDialogState(() {
                                      jawabanDipilih = index;
                                      pesan = 'Belum tepat, coba lagi ya! 💪';
                                    });

                                    await _putarEfek('wrong.mp3');
                                  }
                                },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: jawabanDipilih == index
                                ? (jawabanBenar ? Colors.green : Colors.red)
                                : const Color(0xFF6A35D9),
                            side: BorderSide(
                              color: jawabanDipilih == index
                                  ? (jawabanBenar ? Colors.green : Colors.red)
                                  : const Color(0xFF6A35D9),
                            ),
                          ),
                          child: Text(
                            '${String.fromCharCode(65 + index)}. ${pilihan[index]}',
                          ),
                        ),
                      ),
                    );
                  }),

                  if (pesan != null)
                    Text(
                      pesan!,
                      style: TextStyle(
                        color: jawabanBenar ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );

    _dialogAktivitasTampil = false;

    if (!mounted) return;

    // Video dilanjutkan setelah semua soal selesai dijawab benar.
    if (hasil == true) {
      await _controller.play();
    }
  }

  @override
  void dispose() {
    _timerCekWaktu?.cancel();
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FA),
      appBar: AppBar(
        title: Text(
          widget.judul,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF6A35D9),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<void>(
        future: _inisialisasiVideo,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Video gagal dibuka. Periksa file video kamu.'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                widget.judul,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF30205D),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Yuk, kenali teknologi dan perannya dalam '
                'kehidupan sehari-hari!',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF66667A),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),

              // Area pemutar video
              Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 750),
                        child: AspectRatio(
                          aspectRatio: _controller.value.aspectRatio,
                          child: VideoPlayer(_controller),
                        ),
                      ),
                    ),
                    Container(
                      color: const Color(0xFF30205D),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          // Progress bar video
                          VideoProgressIndicator(
                            _controller,
                            allowScrubbing: true,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            colors: const VideoProgressColors(
                              playedColor: Color(0xFF4FC3F7),
                              bufferedColor: Colors.white38,
                              backgroundColor: Colors.white24,
                            ),
                          ),

                          Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    if (_controller.value.isPlaying) {
                                      _controller.pause();
                                    } else {
                                      _controller.play();
                                    }
                                  });
                                },
                                icon: Icon(
                                  _controller.value.isPlaying
                                      ? Icons.pause_circle_filled
                                      : Icons.play_circle_fill,
                                  color: Colors.white,
                                  size: 38,
                                ),
                              ),

                              const SizedBox(width: 8),

                              const Expanded(
                                child: Text(
                                  'Video Pembelajaran TechMate',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                              ),

                              // Waktu berjalan dan total durasi
                              ValueListenableBuilder<VideoPlayerValue>(
                                valueListenable: _controller,
                                builder: (context, value, child) {
                                  String formatWaktu(Duration waktu) {
                                    final menit = waktu.inMinutes
                                        .remainder(60)
                                        .toString()
                                        .padLeft(2, '0');

                                    final detik = waktu.inSeconds
                                        .remainder(60)
                                        .toString()
                                        .padLeft(2, '0');

                                    return '$menit:$detik';
                                  }

                                  return Text(
                                    '${formatWaktu(value.position)} / '
                                    '${formatWaktu(value.duration)}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Deskripsi video
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.menu_book_rounded, color: Color(0xFF6A35D9)),
                        SizedBox(width: 10),
                        Text(
                          'Tentang Materi',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF30205D),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Video ini membahas pengertian teknologi '
                      'menurut para ahli serta bagaimana teknologi '
                      'membantu manusia dalam menjalankan '
                      'aktivitas sehari-hari.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: Color(0xFF66667A),
                      ),
                    ),
                    SizedBox(height: 18),
                    Text(
                      'Tujuan Pembelajaran',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF30205D),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '• Memahami pengertian teknologi.\n'
                      '• Mengetahui peran teknologi dalam kehidupan.\n'
                      '• Mengenali contoh penggunaan teknologi.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.8,
                        color: Color(0xFF66667A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
