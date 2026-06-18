import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class PostureSummaryScreen extends StatelessWidget {
  final int finalPitch;
  final int durationInSeconds;

  const PostureSummaryScreen({
    super.key,
    required this.finalPitch,
    required this.durationInSeconds,
  });

  @override
  Widget build(BuildContext context) {
    final minutes = (durationInSeconds / 60).floor();
    final seconds = durationInSeconds % 60;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan Postur'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.analytics_outlined, size: 80, color: AppColors.primary),
            const SizedBox(height: 24),
            const Text(
              'Sesi Monitoring Selesai',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Durasi: $minutes menit $seconds detik', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text('Kemiringan Terakhir: $finalPitch°', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Kembali ke menu sebelumnya
              },
              child: const Text('Kembali ke Beranda'),
            )
          ],
        ),
      ),
    );
  }
}