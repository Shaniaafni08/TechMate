import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../models/materi_model.dart';
import '../widgets/gradient_scaffold.dart';
import 'materi_belajar_page.dart';

import 'package:audioplayers/audioplayers.dart';

class DetailMateriPage extends StatefulWidget {
  final MateriModel materi;

  const DetailMateriPage({super.key, required this.materi});

  @override
  State<DetailMateriPage> createState() => _DetailMateriPageState();
}

class _DetailMateriPageState extends State<DetailMateriPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> _putarSuaraKlik() async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource('audio/klik.mp3'));
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: widget.materi.judul,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar materi responsif
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 650),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      color: Colors.white,
                      child: Image.asset(
                        switch (widget.materi.judul) {
                          'Pengenalan Teknologi' =>
                            'assets/images/pengenalan_teknologi.png',
                          'Sistem Komputer' =>
                            'assets/images/sistem_komputer.png',
                          'Jaringan dan Internet' =>
                            'assets/images/jaringan_internet.png',
                          'Keamanan Digital' =>
                            'assets/images/keamanan_digital.png',
                          'Artificial Intelligence (AI)' =>
                            'assets/images/ai.png',
                          _ => 'assets/images/ai.png',
                        },
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            // Judul
            Text(
              widget.materi.judul,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 8),

            // Deskripsi
            Text(
              widget.materi.deskripsi,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textGrey,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            // Isi materi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tentang Materi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Pada materi ini kamu akan mempelajari '
                    '${widget.materi.judul.toLowerCase()} secara bertahap. '
                    'Materi disajikan dengan bahasa yang mudah dipahami '
                    'dan dilengkapi dengan contoh agar proses belajar '
                    'menjadi lebih interaktif.',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textGrey,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Tujuan Pembelajaran',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _TujuanItem(text: 'Memahami konsep dasar materi.'),
                  _TujuanItem(text: 'Mengenali contoh penerapannya.'),
                  _TujuanItem(text: 'Mampu menjelaskan kembali materi.'),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Tombol mulai belajar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await _putarSuaraKlik();
                  final prefs = await SharedPreferences.getInstance();

                  await prefs.setString('materiTerakhir', widget.materi.judul);
                  await prefs.setInt('slideTerakhir', 0);

                  if (!context.mounted) return;

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MateriBelajarPage(materi: widget.materi),
                    ),
                  );
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Mulai Belajar'),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _TujuanItem extends StatelessWidget {
  final String text;

  const _TujuanItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: AppColors.purple, size: 19),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textGrey,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
